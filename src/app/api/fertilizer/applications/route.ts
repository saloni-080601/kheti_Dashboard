import { NextRequest, NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';

export const dynamic = 'force-dynamic';

export async function GET(request: NextRequest) {
  const params = new URL(request.url).searchParams;
  const farmId = params.get('farmId');
  const cropId = params.get('cropId');
  try {
    const applications = await prisma.fertilizerApplication.findMany({
      where: { ...(farmId && farmId !== 'ALL' ? { farmId } : {}), ...(cropId ? { cropId } : {}) },
      include: { crop: { include: { field: true, fieldSection: true } }, inventoryItem: true },
      orderBy: [{ applicationDate: 'desc' }, { createdAt: 'desc' }],
    });
    return NextResponse.json(applications);
  } catch {
    return NextResponse.json({ error: 'Unable to load fertilizer applications.' }, { status: 500 });
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const cropId = String(body.cropId || '');
    const applicationDate = new Date(body.applicationDate);
    const rawEntries = Array.isArray(body.entries) && body.entries.length ? body.entries : [{ inventoryItemId: body.inventoryItemId, quantity: body.quantity }];
    const entries = rawEntries.map((entry: any) => ({ inventoryItemId: String(entry.inventoryItemId || ''), quantity: Number(entry.quantity) }));
    if (!cropId || !entries.length || entries.some((entry: { inventoryItemId: string; quantity: number }) => !entry.inventoryItemId || !Number.isFinite(entry.quantity) || entry.quantity <= 0) || Number.isNaN(applicationDate.getTime())) {
      return NextResponse.json({ error: 'Crop, at least one item with a positive quantity, and a valid date are required.' }, { status: 400 });
    }
    const records = await prisma.$transaction(async (tx) => {
      const crop = await tx.crop.findUnique({ where: { id: cropId }, include: { field: true } });
      if (!crop) throw new Error('Crop not found.');
      const created = [];
      for (const entry of entries) {
        const item = await tx.inventoryItem.findFirst({ where: { id: entry.inventoryItemId, farmId: crop.farmId } });
        if (!item) throw new Error('Stock item not found for this farm.');
        const totalCost = entry.quantity * item.unitPrice;
        const record = await tx.fertilizerApplication.create({
          data: { farmId: crop.farmId, cropId, fieldId: crop.fieldId, inventoryItemId: item.id, applicationDate, quantity: entry.quantity, unit: item.unit, unitPrice: item.unitPrice, totalCost, method: body.method?.trim() || null, notes: body.notes?.trim() || null },
          include: { crop: { include: { field: true, fieldSection: true } }, inventoryItem: true },
        });
        await tx.inventoryItem.update({ where: { id: item.id }, data: { quantity: { decrement: entry.quantity } } });
        const expenseCategory = item.category === 'PESTICIDE' ? 'PESTICIDES' : 'FERTILIZERS';
        const kindLabel = item.category === 'PESTICIDE' ? 'Pesticide' : 'Fertilizer';
        await tx.expense.create({ data: { farmId: crop.farmId, fieldId: crop.fieldId, cropId, category: expenseCategory, title: `${item.name} applied to ${crop.name}`, amount: totalCost, date: applicationDate, paymentStatus: 'PAID', paymentMode: 'CASH', notes: `${kindLabel} application: ${entry.quantity} ${item.unit}${body.method ? `; ${body.method}` : ''}${body.notes ? `; ${body.notes}` : ''}` } });
        created.push(record);
      }
      return created;
    }, { maxWait: 10_000, timeout: 30_000 });
    return NextResponse.json(records.length === 1 ? records[0] : { count: records.length, applications: records }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Unable to save fertilizer application.';
    return NextResponse.json({ error: message }, { status: /not found/i.test(message) ? 404 : 400 });
  }
}
