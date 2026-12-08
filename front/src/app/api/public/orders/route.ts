import { NextResponse } from "next/server";
import { db } from "@/lib/db";
import { bearerToken, verifyPublicToken } from "@/lib/public-auth";
import { reference } from "@/lib/reference";

export const dynamic = "force-dynamic";

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
};

type Line = {
  variantId?: unknown;
  nameAr?: unknown;
  qty?: unknown;
  unitPrice?: unknown;
};

export async function OPTIONS() {
  return new NextResponse(null, { status: 204, headers });
}

export async function POST(request: Request) {
  const userId = verifyPublicToken(bearerToken(request));
  if (!userId) {
    return NextResponse.json(
      { ok: false, message: "سجل الدخول أولاً" },
      { status: 401, headers },
    );
  }

  try {
    const body = (await request.json()) as Record<string, unknown>;
    const rawLines = Array.isArray(body.lines) ? (body.lines as Line[]) : [];
    const lines = rawLines
      .map((line) => ({
        variantId: String(line.variantId ?? ""),
        nameAr: String(line.nameAr ?? "منتج راحتك"),
        qty: Math.max(1, Number(line.qty) || 1),
        unitPrice: Math.max(0, Number(line.unitPrice) || 0),
      }))
      .filter((line) => line.variantId.length > 0);

    if (lines.length === 0) {
      return NextResponse.json(
        { ok: false, message: "السلة فارغة" },
        { status: 400, headers },
      );
    }

    const subtotal = lines.reduce(
      (sum, line) => sum + line.unitPrice * line.qty,
      0,
    );
    const shippingFlat = Number(process.env.SHIPPING_FLAT ?? "2500");
    const freeThreshold = Number(process.env.FREE_SHIPPING_THRESHOLD ?? "30000");
    const shipping = subtotal >= freeThreshold ? 0 : shippingFlat;
    const vat = Math.round(
      subtotal * (Number(process.env.VAT_RATE ?? "15") / 100),
    );
    const address = String(body.address ?? "").trim();

    const order = await db.order.create({
      data: {
        number: reference("OR"),
        userId,
        status: "pending",
        paymentMethod: String(body.paymentMethod ?? "cod"),
        subtotal,
        shipping,
        vat,
        total: subtotal + shipping + vat,
        addressSnapshot: { address, note: String(body.note ?? "") },
        note: String(body.note ?? "") || null,
        items: {
          create: lines.map((line) => ({
            variantId: line.variantId,
            nameAr: line.nameAr,
            qty: line.qty,
            unitPrice: line.unitPrice,
            lineTotal: line.unitPrice * line.qty,
          })),
        },
      },
    });

    return NextResponse.json(
      { ok: true, number: order.number, total: order.total },
      { headers },
    );
  } catch {
    return NextResponse.json(
      { ok: false, message: "تعذر إنشاء الطلب" },
      { status: 500, headers },
    );
  }
}
