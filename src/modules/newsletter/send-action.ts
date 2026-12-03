"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";
import { db } from "@/lib/db";
import { requireAdmin } from "@/lib/session";
import { sendNewsletterEmail } from "@/modules/newsletter/send";

export type SendState = { ok: boolean; message?: string; sent?: number; failed?: number };

const schema = z.object({
  subject: z.string().trim().min(3, "اكتب عنوان النشرة").max(150),
  body: z.string().trim().min(10, "اكتب محتوى النشرة (10 أحرف على الأقل)").max(8000),
});

export async function sendNewsletterAction(_state: SendState, formData: FormData): Promise<SendState> {
  await requireAdmin();
  const parsed = schema.safeParse({
    subject: formData.get("subject") ?? "",
    body: formData.get("body") ?? "",
  });
  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const subscribers = await db.newsletterSubscriber.findMany({
    where: { isActive: true },
    select: { email: true },
  });
  if (subscribers.length === 0) {
    return { ok: false, message: "لا يوجد مشتركون نشطون لإرسال النشرة لهم" };
  }

  let sent = 0;
  let failed = 0;
  for (const subscriber of subscribers) {
    try {
      await sendNewsletterEmail({ to: subscriber.email, ...parsed.data });
      sent += 1;
    } catch {
      failed += 1;
    }
  }

  revalidatePath("/admin/newsletter");
  return {
    ok: failed === 0,
    sent,
    failed,
    message: failed === 0
      ? `تم إرسال النشرة إلى ${sent} مشترك بنجاح`
      : `تم الإرسال إلى ${sent} وفشل الإرسال إلى ${failed} — راجع إعدادات SMTP`,
  };
}
