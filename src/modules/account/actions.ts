"use server";

import { revalidatePath } from "next/cache";
import bcrypt from "bcryptjs";
import { z } from "zod";
import { db } from "@/lib/db";
import { getSessionUser } from "@/lib/session";
import { normalizePhone, phonePattern } from "@/lib/phone";

export type ProfileState = { ok: boolean; message?: string };

const emailSchema = z.string().trim().toLowerCase().email("أدخل بريداً إلكترونياً صحيحاً");

const profileSchema = z.object({
  name: z.string().trim().min(3, "الاسم 3 أحرف على الأقل"),
  email: emailSchema,
  phone: z.string().trim().regex(phonePattern, "أدخل رقم جوال صحيح مع كود البلاد").optional().or(z.literal("")),
  avatarUrl: z.string().trim().max(2_000_000, "الصورة كبيرة جداً").nullable().optional(),
});

export async function updateProfile(_state: ProfileState, formData: FormData): Promise<ProfileState> {
  const user = await getSessionUser();
  if (!user) return { ok: false, message: "سجل دخولك أولاً" };

  const rawPhone = normalizePhone(formData.get("phone"), formData.get("phone-local"));
  const parsed = profileSchema.safeParse({
    name: formData.get("name") ?? "",
    email: formData.get("email") ?? "",
    phone: rawPhone || undefined,
    avatarUrl: formData.get("avatarUrl") || null,
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  // Never let a customer change their role through this action.
  const duplicateEmail = await db.user.findFirst({
    where: { email: parsed.data.email, id: { not: user.id } },
  });
  if (duplicateEmail) return { ok: false, message: "هذا البريد مستخدم بحساب آخر" };

  if (parsed.data.phone) {
    const duplicatePhone = await db.user.findFirst({
      where: { phone: parsed.data.phone, id: { not: user.id } },
    });
    if (duplicatePhone) return { ok: false, message: "رقم الجوال مستخدم بحساب آخر" };
  }

  await db.user.update({
    where: { id: user.id },
    data: {
      name: parsed.data.name,
      email: parsed.data.email,
      phone: parsed.data.phone || null,
      avatarUrl: parsed.data.avatarUrl,
    },
  });

  revalidatePath("/account");
  return { ok: true, message: "تم حفظ بياناتك بنجاح" };
}

const passwordSchema = z.object({
  current: z.string().min(1, "أدخل كلمة المرور الحالية"),
  next: z.string().min(6, "كلمة المرور الجديدة 6 أحرف على الأقل"),
});

export async function changePassword(_state: ProfileState, formData: FormData): Promise<ProfileState> {
  const user = await getSessionUser();
  if (!user) return { ok: false, message: "سجل دخولك أولاً" };

  const parsed = passwordSchema.safeParse({
    current: formData.get("current") ?? "",
    next: formData.get("next") ?? "",
  });
  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const record = await db.user.findUnique({ where: { id: user.id }, select: { passwordHash: true } });
  if (!record || !(await bcrypt.compare(parsed.data.current, record.passwordHash))) {
    return { ok: false, message: "كلمة المرور الحالية غير صحيحة" };
  }

  await db.user.update({
    where: { id: user.id },
    data: { passwordHash: await bcrypt.hash(parsed.data.next, 10) },
  });

  revalidatePath("/account");
  return { ok: true, message: "تم تغيير كلمة المرور بنجاح" };
}
