"use server";

import { randomUUID } from "crypto";
import { revalidatePath } from "next/cache";
import { z } from "zod";
import { db } from "@/lib/db";
import { requireAdmin } from "@/lib/session";
import { sendNewsletterEmail } from "@/modules/newsletter/send";
import { computeNextRun, getCampaigns, saveCampaigns } from "@/modules/newsletter/schedule";

export type SendState = { ok: boolean; message?: string; sent?: number; failed?: number };

const schema = z.object({
  subject: z.string().trim().min(3, "اكتب عنوان النشرة").max(150),
  body: z.string().trim().min(10, "اكتب محتوى النشرة (10 أحرف على الأقل)").max(8000),
  frequency: z.enum(["once", "weekly", "monthly"]).default("once"),
  day: z.coerce.number().int().min(0).max(31).default(0),
  time: z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/, "اختر وقتاً صحيحاً").default("09:00"),
});

export async function sendNewsletterAction(_state: SendState, formData: FormData): Promise<SendState> {
  await requireAdmin();
  const parsed = schema.safeParse({
    subject: formData.get("subject") ?? "",
    body: formData.get("body") ?? "",
    frequency: formData.get("frequency") ?? "once",
    day: formData.get("day") ?? "0",
    time: formData.get("time") ?? "09:00",
  });
  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const { subject, body, frequency, day, time } = parsed.data;

  if (frequency !== "once") {
    const campaigns = await getCampaigns();
    campaigns.push({
      id: randomUUID(),
      subject,
      body,
      frequency,
      day,
      time,
      nextRunAt: computeNextRun(frequency, day, time).toISOString(),
      createdAt: new Date().toISOString(),
    });
    await saveCampaigns(campaigns);
    revalidatePath("/admin/newsletter");
    return {
      ok: true,
      message: `تم حفظ النشرة ${frequency === "weekly" ? "الأسبوعية" : "الشهرية"} — موعد الإرسال القادم: ${new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(new Date(campaigns[campaigns.length - 1].nextRunAt))}`,
    };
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
  let lastError = "";
  for (const subscriber of subscribers) {
    try {
      await sendNewsletterEmail({ to: subscriber.email, subject, body });
      sent += 1;
    } catch (error) {
      failed += 1;
      lastError = error instanceof Error ? error.message : String(error);
      console.error(`[newsletter] failed to send to ${subscriber.email}:`, error);
    }
  }

  revalidatePath("/admin/newsletter");
  return {
    ok: failed === 0,
    sent,
    failed,
    message: failed === 0
      ? `تم إرسال النشرة إلى ${sent} مشترك بنجاح`
      : `تم الإرسال إلى ${sent} وفشل الإرسال إلى ${failed}${lastError ? ` — السبب: ${lastError}` : " — راجع إعدادات SMTP"}`,
  };
}
