import { NextRequest, NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';
import { convertFertilizerQuantity } from '@/lib/fertilizer-units';

export const dynamic = 'force-dynamic';

export async function PATCH(request: NextRequest, { params }: { params: { id: string } }) {
  try {
    const body = await request.json();
    const cropId = String(body.cropId || '');
    const name = String(body.name || '').trim();
    const rows = body.items;
    if (!cropId || !name || !Array.isArray(rows) || rows.length < 2) {
      return NextResponse.json({ error: 'Choose a crop, combination name, and at least two pesticides.' }, { status: 400 });
    }

    const saved = await prisma.$transaction(async (tx) => {
      const existing = await tx.cropSprayMix.findUnique({ where: { id: params.id }, include: { crop: true } });
      if (!existing) throw new Error('Saved pesticide combination not found.');
      const crop = await tx.crop.findUnique({ where: { id: cropId } });
      if (!crop || crop.farmId !== existing.crop.farmId) throw new Error('Choose a crop from the same farm.');

      const ids = rows.map((row: any) => String(row.inventoryItemId || ''));
      if (ids.some((id: string) => !id) || new Set(ids).size !== ids.length) throw new Error('Select each pesticide only once in a combination.');
      const stockItems = await tx.inventoryItem.findMany({ where: { id: { in: ids }, farmId: crop.farmId } });
      if (stockItems.length !== ids.length) throw new Error('One or more selected items are not in stock for this farm.');
      const stockById = new Map(stockItems.map((item) => [item.id, item]));
      const cleanRows = rows.map((row: any) => {
        const inventoryItemId = String(row.inventoryItemId);
        const quantity = Number(row.quantity);
        const unit = String(row.unit || '');
        const stock = stockById.get(inventoryItemId)!;
        if (!Number.isFinite(quantity) || quantity <= 0 || !unit) throw new Error(`Enter a valid dose for ${stock.name}.`);
        convertFertilizerQuantity(quantity, unit, stock.unit);
        return { inventoryItemId, quantity, unit };
      });
      return tx.cropSprayMix.update({
        where: { id: params.id },
        data: { cropId, name, items: JSON.stringify(cleanRows) },
        include: { crop: { include: { field: true, fieldSection: true } } },
      });
    }, { maxWait: 10_000, timeout: 30_000 });
    return NextResponse.json(saved);
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Unable to update pesticide combination.';
    return NextResponse.json({ error: message }, { status: /not found/i.test(message) ? 404 : 400 });
  }
}

export async function DELETE(_request: NextRequest, { params }: { params: { id: string } }) {
  try {
    const existing = await prisma.cropSprayMix.findUnique({ where: { id: params.id } });
    if (!existing) throw new Error('Saved pesticide combination not found.');
    await prisma.cropSprayMix.delete({ where: { id: params.id } });
    return NextResponse.json({ success: true });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Unable to delete pesticide combination.';
    return NextResponse.json({ error: message }, { status: /not found/i.test(message) ? 404 : 400 });
  }
}
