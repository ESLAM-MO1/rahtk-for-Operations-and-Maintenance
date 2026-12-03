"use server";

import { redirect } from "next/navigation";
import bcrypt from "bcryptjs";
import { z } from "zod";
import { db } from "@/lib/db";
import { createSession, destroySession, getSessionUser } from "@/lib/session";
import { PLACE_TYPES } from "@/lib/options";
import { normalizePhone, phonePattern } from "@/lib/phone";

export type AuthState = {
  ok: boolean;
  message?: string;
};

const emailSchema = z.string().trim().toLowerCase().email("أدخل بريداً إلكترونياً صحيحاً");
const passwordSchema = z.string().min(6, "كلمة المرور 6 أحرف على الأقل");
const phoneSchema = z.string().trim().regex(phonePattern, "أدخل رقم جوال صحيح مع كود البلاد");

const loginSchema = z.object({
  email: emailSchema,
  password: passwordSchema,
});

const registerSchema = z.object({
  name: z.string().trim().min(3, "الاسم 3 أحرف على الأقل"),
  email: emailSchema,
  phone: phoneSchema.optional().or(z.literal("")),
  password: passwordSchema,
  companyName: z.string().trim().optional(),
  companyType: z.enum(PLACE_TYPES).optional(),
  taxNumber: z
    .string()
    .trim()
    .regex(/^\d{15}$/, "الرقم الضريبي 15 رقماً")
    .optional()
    .or(z.literal("")),
});

export async function loginAction(_state: AuthState, formData: FormData): Promise<AuthState> {
  const parsed = loginSchema.safeParse({
    email: formData.get("email"),
    password: formData.get("password"),
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const user = await db.user.findUnique({ where: { email: parsed.data.email } });
  if (!user || !(await bcrypt.compare(parsed.data.password, user.passwordHash))) {
    return { ok: false, message: "البريد الإلكتروني أو كلمة المرور غير صحيحة" };
  }

  await createSession(user.id);
  redirect(user.role === "admin" || user.role === "staff" ? "/admin" : "/account");
}

export async function registerAction(_state: AuthState, formData: FormData): Promise<AuthState> {
  const rawPhone = normalizePhone(formData.get("phone"), formData.get("phone-local"));
  const parsed = registerSchema.safeParse({
    name: formData.get("name"),
    email: formData.get("email"),
    phone: rawPhone || undefined,
    password: formData.get("password"),
    companyName: formData.get("companyName"),
    companyType: formData.get("companyType") || undefined,
    taxNumber: formData.get("taxNumber"),
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const exists = await db.user.findUnique({ where: { email: parsed.data.email } });
  if (exists) {
    return { ok: false, message: "هذا البريد مسجل مسبقاً، جرّب تسجيل الدخول" };
  }
  if (parsed.data.phone) {
    const phoneTaken = await db.user.findUnique({ where: { phone: parsed.data.phone } });
    if (phoneTaken) {
      return { ok: false, message: "رقم الجوال مستخدم بحساب آخر" };
    }
  }

  const passwordHash = await bcrypt.hash(parsed.data.password, 10);
  const wantsCompany = Boolean(parsed.data.companyName);

  const user = await db.user.create({
    data: {
      name: parsed.data.name,
      email: parsed.data.email,
      phone: parsed.data.phone || null,
      passwordHash,
      ...(wantsCompany
        ? {
            company: {
              create: {
                name: parsed.data.companyName!,
                type: parsed.data.companyType ?? "office",
                taxNumber: parsed.data.taxNumber || null,
                status: "pending",
              },
            },
          }
        : {}),
    },
  });

  await createSession(user.id);
  redirect("/account");
}

export async function logoutAction() {
  await destroySession();
  redirect("/");
}

export async function currentUser() {
  return getSessionUser();
}
