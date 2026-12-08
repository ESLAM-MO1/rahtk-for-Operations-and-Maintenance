import { NextResponse } from "next/server";
import { db } from "@/lib/db";
import { reference } from "@/lib/reference";

export const dynamic = "force-dynamic";

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
};

export async function OPTIONS() {
  return new NextResponse(null, { status: 204, headers });
}

export async function POST(request: Request) {
  try {
    const body = (await request.json()) as Record<string, unknown>;
    const contactName = String(body.contactName ?? "").trim();
    const phone = String(body.phone ?? "").trim();
    const service = String(body.service ?? "").trim();
    const note = String(body.note ?? "").trim();

    if (contactName.length < 2 || phone.length < 9) {
      return NextResponse.json(
        { ok: false, message: "الاسم ورقم الجوال مطلوبان" },
        { status: 400, headers },
      );
    }

    const quote = await db.quote.create({
      data: {
        number: reference("QT"),
        contactName,
        phone,
        placeType: "company",
        note: `الخدمة: ${service || "عام"}\n${note}`.trim(),
        status: "requested",
      },
    });

    return NextResponse.json({ ok: true, number: quote.number }, { headers });
  } catch {
    return NextResponse.json(
      { ok: false, message: "تعذر إرسال الطلب" },
      { status: 500, headers },
    );
  }
}
