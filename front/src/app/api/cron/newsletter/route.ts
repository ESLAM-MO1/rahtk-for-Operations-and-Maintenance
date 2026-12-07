import { NextResponse } from "next/server";
import { db } from "@/lib/db";
import { env } from "@/lib/env";
import { sendNewsletterEmail } from "@/modules/newsletter/send";
import { computeNextRun, getCampaigns, saveCampaigns } from "@/modules/newsletter/schedule";

export const dynamic = "force-dynamic";

export async function GET(request: Request) {
  const auth = request.headers.get("authorization");
  if (auth !== `Bearer ${env.CRON_SECRET}`) {
    return NextResponse.json({ error: "unauthorized" }, { status: 401 });
  }

  const now = new Date();
  const campaigns = await getCampaigns();
  const due = campaigns.filter((campaign) => new Date(campaign.nextRunAt) <= now);
  if (due.length === 0) {
    return NextResponse.json({ processed: 0, remaining: campaigns.length });
  }

  const subscribers = await db.newsletterSubscriber.findMany({
    where: { isActive: true },
    select: { email: true },
  });

  let sent = 0;
  let failed = 0;
  for (const campaign of due) {
    for (const subscriber of subscribers) {
      try {
        await sendNewsletterEmail({
          to: subscriber.email,
          subject: campaign.subject,
          body: campaign.body,
        });
        sent += 1;
      } catch {
        failed += 1;
      }
    }
    campaign.nextRunAt = computeNextRun(campaign.frequency, campaign.day, campaign.time, now).toISOString();
  }

  await saveCampaigns(campaigns);
  return NextResponse.json({ processed: due.length, sent, failed, remaining: campaigns.length });
}
