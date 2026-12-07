"use server";

import { revalidatePath } from "next/cache";
import { db } from "@/lib/db";
import { getSessionUser } from "@/lib/session";

function monthFromNow() {
  const date = new Date();
  date.setMonth(date.getMonth() + 1);
  return date;
}

export async function subscribeToPackage(packageId: string): Promise<{ ok: boolean; message: string }> {
  const user = await getSessionUser();
  if (!user) return { ok: false, message: "سجل دخولك لتفعيل الاشتراك الشهري" };

  const item = await db.package.findUnique({ where: { id: packageId } });
  if (!item || !item.isActive) return { ok: false, message: "الباقة غير متاحة حالياً" };
  if (!item.subscriptionPrice) return { ok: false, message: "هذه الباقة بدون اشتراك شهري" };

  const exists = await db.subscription.findFirst({
    where: { userId: user.id, packageId, status: "active" },
    select: { id: true },
  });
  if (exists) return { ok: false, message: "عندك اشتراك نشط على هذه الباقة" };

  await db.subscription.create({
    data: {
      userId: user.id,
      packageId,
      interval: "monthly",
      price: item.subscriptionPrice,
      status: "active",
      nextRunAt: monthFromNow(),
    },
  });

  revalidatePath("/account");
  return { ok: true, message: "تم تفعيل الاشتراك الشهري — نجهز أول شحنة خلال يومين." };
}

export async function cancelSubscription(subscriptionId: string): Promise<{ ok: boolean; message: string }> {
  const user = await getSessionUser();
  if (!user) return { ok: false, message: "سجل دخولك أولاً" };

  // Owner check: only the subscriber can cancel
  const subscription = await db.subscription.findUnique({ where: { id: subscriptionId }, select: { userId: true } });
  if (!subscription || subscription.userId !== user.id) return { ok: false, message: "الاشتراك غير موجود" };

  await db.subscription.update({ where: { id: subscriptionId }, data: { status: "cancelled" } });
  revalidatePath("/account");
  return { ok: true, message: "تم إلغاء الاشتراك." };
}
