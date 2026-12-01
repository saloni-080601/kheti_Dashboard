import { NextRequest, NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';

export const dynamic = 'force-dynamic';

export async function GET(request: NextRequest) {
  const farmId = new URL(request.url).searchParams.get('farmId');
  const farmFilter = farmId && farmId !== 'ALL' ? { farmId } : {};

  try {
    const [inventoryItems, crops] = await Promise.all([
      prisma.inventoryItem.findMany({
        where: { ...farmFilter },
        select: { id: true, farmId: true, name: true, quantity: true, unit: true, unitPrice: true, minStockAlert: true, notes: true, category: true },
        orderBy: { name: 'asc' },
      }),
      prisma.crop.findMany({
        where: farmFilter,
        select: {
          id: true,
          farmId: true,
          fieldId: true,
          name: true,
          area: true,
          variety: true,
          field: { select: { name: true } },
          fieldSection: { select: { name: true } },
        },
        orderBy: { sowingDate: 'desc' },
      }),
    ]);

    return NextResponse.json({ inventoryItems, crops });
  } catch {
    return NextResponse.json({ error: 'Unable to load pesticide options.' }, { status: 500 });
  }
}
