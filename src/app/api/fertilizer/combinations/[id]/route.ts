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
      return NextResponse.json({ error: 'Choose a crop, combination name, and at least two fertilizers.' }, { status: 400 });
    }

    const saved = await prisma.$transaction(async (tx) => {
      const existing = await tx.cropFertilizerMix.findUnique({ where: { id: params.id }, include: { crop: true } });
      if (!existing) throw new Error('Saved fertilizer combination not found.');
      const crop = await tx.crop.findUnique({ where: { id: cropId } });
      if (!crop || crop.farmId !== existing.crop.farmId) throw new Error('Choose a crop from the same farm.');

      const ids = rows.map((row: any) => String(row.inventoryItemId || ''));
      if (ids.some((id: string) => !id) || new Set(ids).size !== ids.length) throw new Error('Select each item only once in a combination.');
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
      return tx.cropFertilizerMix.update({
        where: { id: params.id },
        data: { cropId, name, items: JSON.stringify(cleanRows) },
        include: { crop: { include: { field: true, fieldSection: true } } },
      });
    }, { maxWait: 10_000, timeout: 30_000 });
    return NextResponse.json(saved);
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Unable to update fertilizer combination.';
    return NextResponse.json({ error: message }, { status: /not found/i.test(message) ? 404 : 400 });
  }
}
