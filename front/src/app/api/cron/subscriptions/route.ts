import { NextResponse } from "next/server";
import { env } from "@/lib/env";
import { runSubscriptionRenewals } from "@/modules/subscriptions/renewals";

// Monthly subscription renewal job. Triggered by an external scheduler that
// sends the secret; safe to call repeatedly, each due subscription runs once.
export async function GET(request: Request) {
  const secret = request.headers.get("x-cron-secret");
  if (secret !== env.CRON_SECRET) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
  }

  const summary = await runSubscriptionRenewals();
  return NextResponse.json(summary);
}
