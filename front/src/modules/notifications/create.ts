import "server-only";
import { db } from "@/lib/db";

type NotificationInput = {
  title: string;
  body: string;
  href: string | null;
  kind: string;
};

/** Store a notification in a customer's bell. Silently skips anonymous leads. */
export async function notifyCustomer(userId: string | null | undefined, input: NotificationInput) {
  if (!userId) return;
  await db.notification.create({ data: { userId, ...input } });
}

/** Store the same notification in every admin/staff bell. */
export async function notifyAdmins(input: NotificationInput) {
  const staff = await db.user.findMany({
    where: { role: { in: ["admin", "staff"] } },
    select: { id: true },
  });
  if (staff.length === 0) return;
  await db.notification.createMany({
    data: staff.map((user) => ({ userId: user.id, ...input })),
  });
}
