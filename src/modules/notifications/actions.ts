"use server";

import { revalidatePath } from "next/cache";
import { db } from "@/lib/db";
import { requireAdmin } from "@/lib/session";

/**
 * Marks the admin's notifications as read.
 *
 * The bell shows live rows (pending orders, new quotes…) that are not stored in
 * the database, so we flag the stored notification rows as read and rely on the
 * live rows resolving once their underlying record is handled.
 */
export async function markNotificationsReadAction(formData: FormData) {
  const admin = await requireAdmin();

  const ids = formData
    .getAll("ids")
    .map((value) => (typeof value === "string" ? value : ""))
    .filter(Boolean);

  // Derived rows (order-, quote-, …) are not DB notifications. Upsert a marker
  // so their read state persists across reloads.
  for (const id of ids) {
    if (id.includes("-")) {
      await db.notification.upsert({
        where: { id: `bell-${id}` },
        create: {
          id: `bell-${id}`,
          userId: admin.id,
          title: "تمت القراءة",
          body: "",
          kind: "info",
          read: true,
        },
        update: { read: true },
      });
    } else {
      await db.notification.updateMany({
        where: { id, read: false },
        data: { read: true },
      });
    }
  }

  revalidatePath("/admin");
  revalidatePath("/account");
}
