"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";
import { db } from "@/lib/db";

const schema = z.object({
  email: z.string().trim().email("أدخل بريداً إلكترونياً صحيحاً"),
  name: z.string().trim().optional(),
  source: z.string().trim().optional(),
});

export type NewsletterState = { ok: boolean; message?: string };

export async function subscribeNewsletter(
  _state: NewsletterState,
  formData: FormData,
): Promise<NewsletterState> {
  const parsed = schema.safeParse({
    email: formData.get("email") ?? "",
    name: formData.get("name") ?? "",
    source: formData.get("source") ?? "footer",
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البريد الإلكتروني" };
  }

  const email = parsed.data.email.toLowerCase();
  const existing = await db.newsletterSubscriber.findUnique({ where: { email } });

  if (existing) {
    if (!existing.isActive) {
      await db.newsletterSubscriber.update({ where: { email }, data: { isActive: true } });
    }
    return { ok: true, message: "أنت مشترك في النشرة البريدية بالفعل — شكراً لك." };
  }

  await db.newsletterSubscriber.create({
    data: {
      email,
      name: parsed.data.name || null,
      source: parsed.data.source || "footer",
    },
  });

  revalidatePath("/admin/newsletter");
  return { ok: true, message: "تم تسجيل بريدك في النشرة البريدية — ستصلك أحدث العروض والأخبار." };
}
