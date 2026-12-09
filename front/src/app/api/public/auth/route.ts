import { NextResponse } from "next/server";
import bcrypt from "bcryptjs";
import { db } from "@/lib/db";
import { PLACE_TYPES } from "@/lib/options";
import { phonePattern } from "@/lib/phone";
import { signPublicToken } from "@/lib/public-auth";

export const dynamic = "force-dynamic";

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
};

export async function OPTIONS() {
  return new NextResponse(null, { status: 204, headers });
}

export async function POST(request: Request) {
  try {
    const body = (await request.json()) as Record<string, unknown>;
    const action = String(body.action ?? "login");
    const email = String(body.email ?? "").trim().toLowerCase();
    const password = String(body.password ?? "");

    if (!email.includes("@") || password.length < 6) {
      return NextResponse.json(
        { ok: false, message: "بيانات الدخول غير صحيحة" },
        { status: 400, headers },
      );
    }

    if (action === "register") {
      const name = String(body.name ?? "").trim();
      if (name.length < 3) {
        return NextResponse.json(
          { ok: false, message: "الاسم 3 أحرف على الأقل" },
          { status: 400, headers },
        );
      }
      const exists = await db.user.findUnique({ where: { email } });
      if (exists) {
        return NextResponse.json(
          { ok: false, message: "هذا البريد مسجل مسبقاً" },
          { status: 409, headers },
        );
      }
      const phone = String(body.phone ?? "").trim();
      if (phone && !phonePattern.test(phone)) {
        return NextResponse.json(
          { ok: false, message: "أدخل رقم جوال صحيح مع كود البلاد" },
          { status: 400, headers },
        );
      }

      const companyName = String(body.companyName ?? "").trim();
      const companyType = String(body.companyType ?? "").trim();
      const taxNumber = String(body.taxNumber ?? "").trim();
      if (companyName && !(PLACE_TYPES as readonly string[]).includes(companyType)) {
        return NextResponse.json(
          { ok: false, message: "نوع المنشأة غير صحيح" },
          { status: 400, headers },
        );
      }
      if (taxNumber && !/^\d{15}$/.test(taxNumber)) {
        return NextResponse.json(
          { ok: false, message: "الرقم الضريبي 15 رقماً" },
          { status: 400, headers },
        );
      }

      const user = await db.user.create({
        data: {
          name,
          email,
          phone: phone || null,
          passwordHash: await bcrypt.hash(password, 10),
          ...(companyName
            ? {
                company: {
                  create: {
                    name: companyName,
                    type: companyType || "office",
                    taxNumber: taxNumber || null,
                    status: "pending",
                  },
                },
              }
            : {}),
        },
      });
      return NextResponse.json(
        {
          ok: true,
          token: signPublicToken(user.id),
          user: { id: user.id, name: user.name, email: user.email, phone: user.phone },
        },
        { headers },
      );
    }

    const user = await db.user.findUnique({ where: { email } });
    if (!user || !(await bcrypt.compare(password, user.passwordHash))) {
      return NextResponse.json(
        { ok: false, message: "البريد أو كلمة المرور غير صحيحة" },
        { status: 401, headers },
      );
    }

    return NextResponse.json(
      {
        ok: true,
        token: signPublicToken(user.id),
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          role: user.role,
        },
      },
      { headers },
    );
  } catch {
    return NextResponse.json(
      { ok: false, message: "تعذر تسجيل الدخول" },
      { status: 500, headers },
    );
  }
}
