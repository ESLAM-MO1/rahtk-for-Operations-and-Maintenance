import "server-only";
import { db } from "@/lib/db";

export async function listUserOrders(userId: string) {
  return db.order.findMany({
    where: { userId },
    orderBy: { createdAt: "desc" },
    take: 20,
    include: { items: true },
  });
}

export async function countOrders() {
  return db.order.count();
}
