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
  await requireAdmin();

  const ids = formData
    .getAll("ids")
    .map((value) => (typeof value === "string" ? value : ""))
    .filter(Boolean);

  const storedIds = ids.filter((id) => !id.includes("-"));

  if (storedIds.length > 0) {
    await db.notification.updateMany({
      where: { id: { in: storedIds }, read: false },
      data: { read: true },
    });
  }

  revalidatePath("/admin");
  revalidatePath("/account");
}
