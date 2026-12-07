import "server-only";
import { db } from "@/lib/db";

export type NewsletterCampaign = {
  id: string;
  subject: string;
  body: string;
  frequency: "weekly" | "monthly";
  day: number;
  time: string;
  nextRunAt: string;
  createdAt: string;
};

export const NEWSLETTER_CAMPAIGNS_KEY = "newsletter_campaigns";

export async function getCampaigns(): Promise<NewsletterCampaign[]> {
  const row = await db.setting.findUnique({ where: { key: NEWSLETTER_CAMPAIGNS_KEY } });
  const value = row?.value as NewsletterCampaign[] | undefined;
  return Array.isArray(value) ? value : [];
}

export async function saveCampaigns(campaigns: NewsletterCampaign[]): Promise<void> {
  await db.setting.upsert({
    where: { key: NEWSLETTER_CAMPAIGNS_KEY },
    create: { key: NEWSLETTER_CAMPAIGNS_KEY, value: campaigns as never, group: "newsletter" },
    update: { value: campaigns as never, group: "newsletter" },
  });
}

export function computeNextRun(frequency: "weekly" | "monthly", day: number, time: string, from = new Date()): Date {
  const [hours, minutes] = time.split(":").map(Number);
  const next = new Date(from);
  next.setHours(Number.isFinite(hours) ? hours : 9, Number.isFinite(minutes) ? minutes : 0, 0, 0);

  if (frequency === "weekly") {
    const target = Math.max(0, Math.min(6, day));
    const delta = (target - next.getDay() + 7) % 7 || 7;
    next.setDate(next.getDate() + delta);
  } else {
    const target = Math.max(1, Math.min(31, day));
    next.setDate(target);
    if (next <= from) next.setMonth(next.getMonth() + 1);
  }
  return next;
}
