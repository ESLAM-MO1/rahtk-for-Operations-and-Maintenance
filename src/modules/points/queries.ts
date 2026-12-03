import "server-only";
import { db } from "@/lib/db";

export async function getPointsBalance(userId: string) {
  const aggregate = await db.pointEntry.aggregate({ where: { userId }, _sum: { delta: true } });
  return aggregate._sum.delta ?? 0;
}

export async function listUserSubscriptions(userId: string) {
  return db.subscription.findMany({
    where: { userId },
    orderBy: { createdAt: "desc" },
    include: { package: { select: { nameAr: true, slug: true } } },
  });
}

export async function listUserBookings(userId: string) {
  return db.booking.findMany({
    where: { userId },
    orderBy: { slotStart: "asc" },
    include: { serviceRequest: { select: { kind: true, placeType: true, city: true } } },
  });
}
