import { NextRequest, NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';
import { convertFertilizerQuantity } from '@/lib/fertilizer-units';

export const dynamic = 'force-dynamic';

export async function POST(request: NextRequest, { params }: { params: { id: string } }) {
  try {
    const body = await request.json();
    const applicationDate = new Date(body.applicationDate);
    if (Number.isNaN(applicationDate.getTime())) return NextResponse.json({ error: 'Choose a valid application date.' }, { status: 400 });
    const cropApplications = Array.isArray(body.cropApplications)
      ? body.cropApplications.map((row: any) => ({ cropId: String(row.cropId || ''), area: Number(row.area) }))
      : [{ cropId: '', area: 0 }];
    if (!cropApplications.length || cropApplications.some((row: { cropId: string; area: number }) => !row.cropId || !Number.isFinite(row.area) || row.area <= 0)) {
      return NextResponse.json({ error: 'Select at least one crop and enter a valid area for each crop.' }, { status: 400 });
    }
    if (new Set(cropApplications.map((row: { cropId: string }) => row.cropId)).size !== cropApplications.length) {
      return NextResponse.json({ error: 'Select each crop only once.' }, { status: 400 });
    }
    const records = await prisma.$transaction(async (tx) => {
      const mix = await tx.cropSprayMix.findUnique({ where: { id: params.id }, include: { crop: { include: { field: true } } } });
      if (!mix) throw new Error('Saved pesticide combination not found.');
      const doses = JSON.parse(mix.items) as { inventoryItemId: string; quantity: number; unit: string }[];
      const applied = [];
      const targetCrops = await tx.crop.findMany({ where: { id: { in: cropApplications.map((row: { cropId: string }) => row.cropId) }, farmId: mix.crop.farmId }, include: { field: true, fieldSection: true } });
      if (targetCrops.length !== cropApplications.length) throw new Error('Select crops from the same farm as this combination.');
      const cropById = new Map(targetCrops.map((crop) => [crop.id, crop]));
      for (const cropApplication of cropApplications) {
        const crop = cropById.get(cropApplication.cropId)!;
        for (const dose of doses) {
          const item = await tx.inventoryItem.findFirst({ where: { id: dose.inventoryItemId, farmId: mix.crop.farmId } });
          if (!item) throw new Error('An item in this combination is no longer available in stock.');
          const appliedQuantity = dose.quantity * cropApplication.area;
          const stockQuantity = convertFertilizerQuantity(appliedQuantity, dose.unit, item.unit);
          const totalCost = stockQuantity * item.unitPrice;
          const application = await tx.sprayApplication.create({
            data: { farmId: crop.farmId, cropId: crop.id, fieldId: crop.fieldId, inventoryItemId: item.id, applicationDate, quantity: appliedQuantity, unit: dose.unit, unitPrice: item.unitPrice, totalCost, method: `Combination: ${mix.name}`, notes: `${dose.quantity} ${dose.unit} per acre × ${cropApplication.area} acres` },
            include: { crop: { include: { field: true, fieldSection: true } }, inventoryItem: true },
          });
          await tx.inventoryItem.update({ where: { id: item.id }, data: { quantity: { decrement: stockQuantity } } });
          const expenseCategory = item.category === 'FERTILIZER' ? 'FERTILIZERS' : 'PESTICIDES';
          const kindLabel = item.category === 'FERTILIZER' ? 'Fertilizer' : 'Pesticide';
          await tx.expense.create({ data: { farmId: crop.farmId, fieldId: crop.fieldId, cropId: crop.id, category: expenseCategory, title: `${item.name} applied to ${crop.name} (${mix.name})`, amount: totalCost, date: applicationDate, paymentStatus: 'PAID', paymentMode: 'CASH', notes: `${kindLabel} combination: ${mix.name}; ${dose.quantity} ${dose.unit} per acre × ${cropApplication.area} acres = ${appliedQuantity} ${dose.unit}` } });
          applied.push(application);
        }
      }
      return applied;
    }, {
      maxWait: 10_000,
      timeout: 30_000,
    });
    return NextResponse.json({ count: records.length, applications: records }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Unable to apply pesticide combination.';
    return NextResponse.json({ error: message }, { status: /not found/i.test(message) ? 404 : 400 });
  }
}
