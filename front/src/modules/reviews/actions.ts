"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";
import { db } from "@/lib/db";
import { getSessionUser } from "@/lib/session";
import { notifyReviewReceived } from "@/lib/mail";

export type ReviewState = {
  ok: boolean;
  message?: string;
};

const reviewSchema = z.object({
  productId: z.string().min(1),
  productSlug: z.string().min(1),
  name: z.string().trim().min(2, "اكتب اسمك"),
  rating: z.coerce.number().int().min(1).max(5),
  text: z.string().trim().max(500).optional(),
});

export async function submitReview(_state: ReviewState, formData: FormData): Promise<ReviewState> {
  const user = await getSessionUser();
  if (!user) return { ok: false, message: "سجل دخولك لإضافة تقييم" };

  const parsed = reviewSchema.safeParse({
    productId: formData.get("productId") ?? "",
    productSlug: formData.get("productSlug") ?? "",
    name: formData.get("name") ?? "",
    rating: formData.get("rating") ?? "",
    text: formData.get("text") ?? "",
  });
  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const exists = await db.review.findFirst({
    where: { productId: parsed.data.productId, userId: user.id },
    select: { id: true },
  });
  if (exists) return { ok: false, message: "قيّمت هذا المنتج من قبل" };

  await db.review.create({
    data: {
      productId: parsed.data.productId,
      userId: user.id,
      name: parsed.data.name,
      rating: parsed.data.rating,
      text: parsed.data.text || null,
      status: "pending",
    },
  });

  revalidatePath(`/shop/p/${parsed.data.productSlug}`);
  return { ok: true, message: "شكراً لك — تقييمك يظهر بعد مراجعة الفريق." };
}

const siteReviewSchema = z.object({
  name: z.string().trim().min(2, "اكتب اسمك").max(60),
  rating: z.coerce.number().int().min(1).max(5),
  text: z.string().trim().min(5, "اكتب رأيك باختصار").max(500),
});

export async function submitSiteReview(_state: ReviewState, formData: FormData): Promise<ReviewState> {
  const user = await getSessionUser();
  if (!user) return { ok: false, message: "سجل دخولك من صفحة الحساب لإضافة رأيك" };

  const parsed = siteReviewSchema.safeParse({
    name: formData.get("name") ?? "",
    rating: formData.get("rating") ?? "",
    text: formData.get("text") ?? "",
  });
  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const existing = await db.siteReview.findUnique({ where: { userId: user.id }, select: { id: true } });
  if (existing) return { ok: false, message: "أضفت رأيك من قبل — شكراً لك" };

  await db.siteReview.create({
    data: {
      userId: user.id,
      name: parsed.data.name,
      rating: parsed.data.rating,
      text: parsed.data.text,
      status: "approved",
    },
  });

  revalidatePath("/");
  await notifyReviewReceived({ to: user.email, name: parsed.data.name });
  return { ok: true, message: "تمت إضافة رأيك — شكراً لك" };
}
