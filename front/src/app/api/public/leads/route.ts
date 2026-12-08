import { NextResponse } from "next/server";
import { db } from "@/lib/db";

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
    const name = String(body.name ?? "").trim();
    const phone = String(body.phone ?? "").trim();
    const message = String(body.message ?? "").trim();
    if (name.length < 2 || phone.length < 9 || message.length < 5) {
      return NextResponse.json(
        { ok: false, message: "الاسم والجوال والرسالة مطلوبة" },
        { status: 400, headers },
      );
    }
    const lead = await db.lead.create({
      data: {
        name,
        phone,
        email: String(body.email ?? "").trim() || null,
        message,
        source: String(body.source ?? "contact"),
      },
    });
    return NextResponse.json({ ok: true, id: lead.id }, { headers });
  } catch {
    return NextResponse.json(
      { ok: false, message: "تعذر إرسال الرسالة" },
      { status: 500, headers },
    );
  }
}
