import "server-only";
import { db } from "@/lib/db";

/** All quotes belonging to a customer, with their chat thread and contract. */
export async function listUserQuotes(userId: string) {
  return db.quote.findMany({
    where: { userId },
    orderBy: { createdAt: "desc" },
    select: {
      id: true,
      number: true,
      contactName: true,
      phone: true,
      email: true,
      placeType: true,
      entityName: true,
      status: true,
      note: true,
      createdAt: true,
      contract: { select: { id: true, number: true, status: true } },
      messages: {
        orderBy: { createdAt: "desc" },
        take: 1,
        select: { body: true, authorRole: true, createdAt: true },
      },
    },
  });
}
