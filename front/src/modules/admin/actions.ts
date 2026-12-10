"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { mkdir, unlink, writeFile } from "fs/promises";
import path from "path";
import { randomUUID } from "crypto";
import { Prisma } from "@prisma/client";
import bcrypt from "bcryptjs";
import { db } from "@/lib/db";
import { requireAdmin } from "@/lib/session";
import { toHalalas } from "@/lib/money";
import { HALALAS_PER_EARNED_POINT } from "@/lib/points";
import { notifyCustomer } from "@/modules/notifications/create";

function text(formData: FormData, key: string) {
  const value = formData.get(key);
  return typeof value === "string" ? value.trim() : "";
}

function optionalText(formData: FormData, key: string) {
  const value = text(formData, key);
  return value ? value : null;
}

function flag(formData: FormData, key: string) {
  return formData.get(key) === "on" || formData.get(key) === "true";
}

function money(formData: FormData, key: string) {
  const value = Number(text(formData, key));
  return Number.isFinite(value) && value >= 0 ? toHalalas(value) : null;
}

function back(path: string) {
  revalidatePath(path);
}

export async function updateProductAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  if (!id) redirect("/admin/products?error=missing");

  await db.product.update({
    where: { id },
    data: {
      nameAr: text(formData, "nameAr"),
      shortDesc: optionalText(formData, "shortDesc"),
      description: optionalText(formData, "description"),
      usage: optionalText(formData, "usage"),
      ingredients: optionalText(formData, "ingredients"),
      isActive: flag(formData, "isActive"),
      wholesaleOnly: flag(formData, "wholesaleOnly"),
    },
  });

  back("/admin/products");
  back(`/shop/p/${text(formData, "slug")}`);
  redirect(`/admin/products/${id}?saved=1`);
}

function makeSku(slug: string, size: string, scent: string | null) {
  return `${slug}-${size}${scent ? `-${scent}` : ""}`;
}

async function uniqueSku(base: string) {
  let sku = base;
  let index = 1;
  while (await db.variant.findUnique({ where: { sku }, select: { id: true } })) {
    sku = `${base}-${index++}`;
  }
  return sku;
}

function slugify(value: string) {
  return value
    .toLowerCase()
    .replace(/[^a-z0-9-]+/g, "-")
    .replace(/^-+|-+$/g, "");
}

async function uniqueProductSlug(base: string) {
  const root = base || "product";
  let slug = root;
  let index = 1;
  while (await db.product.findUnique({ where: { slug }, select: { id: true } })) {
    slug = `${root}-${index++}`;
  }
  return slug;
}

export async function createProductAction(formData: FormData) {
  await requireAdmin();
  const subcategoryId = text(formData, "subcategoryId");
  const nameAr = text(formData, "nameAr");
  const size = text(formData, "size");
  const retailPrice = money(formData, "retailPrice");
  const scentValue = text(formData, "scent");
  const scent = scentValue && scentValue !== "none" ? scentValue : null;
  if (!subcategoryId || !nameAr || !size || retailPrice === null) redirect("/admin/products/new?error=missing");

  const requested = slugify(text(formData, "slug"));
  const slug = await uniqueProductSlug(requested);

  const sku = await uniqueSku(makeSku(slug, size, scent));
  const stock = Math.max(0, Math.trunc(Number(text(formData, "stock")) || 0));
  const product = await db.product.create({
    data: {
      slug,
      nameAr,
      subcategoryId,
      shortDesc: optionalText(formData, "shortDesc"),
      description: optionalText(formData, "description"),
      isActive: flag(formData, "isActive"),
      wholesaleOnly: flag(formData, "wholesaleOnly"),
      variants: {
        create: {
          size,
          scent,
          sku,
          retailPrice,
          wholesalePrice: money(formData, "wholesalePrice"),
          stock,
        },
      },
    },
  });

  back("/admin/products");
  back(`/shop/p/${slug}`);
  redirect(`/admin/products/${product.id}?saved=1`);
}

export async function createVariantAction(formData: FormData) {
  await requireAdmin();
  const productId = text(formData, "productId");
  const size = text(formData, "size");
  const retailPrice = money(formData, "retailPrice");
  const scentValue = text(formData, "scent");
  const scent = scentValue && scentValue !== "none" ? scentValue : null;
  if (!productId || !size || retailPrice === null) redirect(`/admin/products/${productId}?error=variant`);

  const product = await db.product.findUnique({ where: { id: productId }, select: { slug: true } });
  if (!product) redirect("/admin/products?error=variant");

  const sku = await uniqueSku(makeSku(product.slug, size, scent));
  const stock = Math.max(0, Math.trunc(Number(text(formData, "stock")) || 0));
  await db.variant.create({
    data: {
      productId,
      size,
      scent,
      sku,
      retailPrice,
      wholesalePrice: money(formData, "wholesalePrice"),
      stock,
    },
  });

  back("/admin/products");
  back(`/shop/p/${product.slug}`);
  redirect(`/admin/products/${productId}?saved=1`);
}

export async function updateVariantAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const retailPrice = money(formData, "retailPrice");
  const wholesalePrice = money(formData, "wholesalePrice");
  const stock = Number(text(formData, "stock"));

  if (!id || retailPrice === null || !Number.isFinite(stock)) redirect("/admin/products?error=variant");

  await db.variant.update({
    where: { id },
    data: {
      retailPrice,
      wholesalePrice,
      stock: Math.max(0, Math.trunc(stock)),
    },
  });

  back("/admin/products");
  redirect(`/admin/products/${text(formData, "productId")}?saved=1`);
}

export async function archiveProductAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const slug = text(formData, "slug");
  if (!id) redirect("/admin/products?error=missing");

  await db.product.update({ where: { id }, data: { isActive: false } });

  back("/admin/products");
  if (slug) back(`/shop/p/${slug}`);
  redirect("/admin/products?archived=1");
}

export async function deleteProductAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const slug = text(formData, "slug");
  if (!id) redirect("/admin/products?error=missing");

  const [orderItems, quoteItems, packageItems] = await Promise.all([
    db.orderItem.count({ where: { variant: { productId: id } } }),
    db.quoteItem.count({ where: { variant: { productId: id } } }),
    db.packageItem.count({ where: { productId: id } }),
  ]);
  if (orderItems + quoteItems + packageItems > 0) redirect(`/admin/products/${id}?error=inUse`);

  const images = await db.productImage.findMany({ where: { productId: id }, select: { url: true } });
  await db.product.delete({ where: { id } });
  for (const image of images) {
    const used = await db.productImage.count({ where: { url: image.url } });
    if (used === 0) await unlink(productImageDiskPath(image.url)).catch(() => {});
  }

  back("/admin/products");
  if (slug) back(`/shop/p/${slug}`);
  redirect("/admin/products?deleted=1");
}

export async function updateOrderStatusAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const status = text(formData, "status");
  const allowed = ["pending", "confirmed", "shipped", "delivered", "cancelled"];
  if (!id || !allowed.includes(status)) redirect("/admin/orders?error=status");

  const order = await db.order.update({ where: { id }, data: { status } });

  // Award loyalty points once per delivered order: 1 point per 10 SAR
  if (status === "delivered" && order.userId) {
    const awarded = await db.pointEntry.findFirst({ where: { orderId: id, reason: "order-delivered" }, select: { id: true } });
    if (!awarded) {
      const earned = Math.floor(order.total / HALALAS_PER_EARNED_POINT);
      if (earned > 0) {
        await db.pointEntry.create({
          data: { userId: order.userId, delta: earned, reason: "order-delivered", orderId: id },
        });
        await notifyCustomer(order.userId, {
          title: `أضفنا ${earned} نقطة لرصيدك`,
          body: `من الطلب ${order.number} — يمكنك استخدامها كخصم في طلبك القادم.`,
          href: "/account",
          kind: "success",
        });
      }
    }
  }

  back("/admin/orders");
  redirect("/admin/orders?saved=1");
}

export async function updateQuoteStatusAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const status = text(formData, "status");
  if (!id || !status) redirect("/admin/requests?error=quote");

  await db.quote.update({ where: { id }, data: { status } });
  back("/admin/requests");
  redirect("/admin/requests?saved=1");
}

export async function updateServiceStatusAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const status = text(formData, "status");
  if (!id || !status) redirect("/admin/requests?error=service");

  const request = await db.serviceRequest.update({ where: { id }, data: { status } });

  // A scheduled visit gets a booking slot: preferred time if given, otherwise +48h
  if (status === "scheduled") {
    const exists = await db.booking.findUnique({ where: { serviceRequestId: id }, select: { id: true } });
    if (!exists) {
      const start = request.preferredAt ?? new Date(Date.now() + 48 * 60 * 60 * 1000);
      await db.booking.create({
        data: {
          serviceRequestId: id,
          slotStart: start,
          slotEnd: new Date(start.getTime() + 2 * 60 * 60 * 1000),
          status: "scheduled",
        },
      });
    }
  }

  back("/admin/requests");
  redirect("/admin/requests?saved=1");
}

export async function updateLeadStatusAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const status = text(formData, "status");
  if (!id || !status) redirect("/admin/requests?error=lead");

  await db.lead.update({ where: { id }, data: { status } });
  back("/admin/requests");
  redirect("/admin/requests?saved=1");
}

export async function updateReviewStatusAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const status = text(formData, "status");
  const allowed = ["approved", "rejected"];
  if (!id || !allowed.includes(status)) redirect("/admin/requests?error=review");

  const review = await db.review.update({
    where: { id },
    data: { status },
    include: { product: { select: { slug: true } } },
  });
  back("/admin/requests");
  back(`/shop/p/${review.product.slug}`);
  redirect("/admin/requests?saved=1");
}

export async function updateCompanyAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const status = text(formData, "status");
  const priceTier = text(formData, "priceTier") || "standard";
  const allowedStatus = ["pending", "approved", "rejected"];
  if (!id || !allowedStatus.includes(status)) redirect("/admin/companies?error=company");

  await db.company.update({ where: { id }, data: { status, priceTier } });
  back("/admin/companies");
  redirect("/admin/companies?saved=1");
}

// Admins can change a user's role; a user can never change their own here.
export async function updateUserRoleAction(formData: FormData) {
  const admin = await requireAdmin();
  const id = text(formData, "id");
  const role = text(formData, "role");
  const allowed = ["customer", "staff", "admin"];
  if (!id || !allowed.includes(role)) redirect("/admin/customers?error=role");
  if (id === admin.id) redirect("/admin/customers?error=self");

  await db.user.update({ where: { id }, data: { role } });
  revalidatePath("/admin/customers");
  redirect("/admin/customers?saved=1");
}

export async function resetUserPasswordAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const password = text(formData, "password");
  if (!id || password.length < 6) redirect("/admin/customers?error=password");

  const passwordHash = await bcrypt.hash(password, 10);
  await db.user.update({ where: { id }, data: { passwordHash } });
  redirect("/admin/customers?saved=1");
}

export async function updateSubscriptionStatusAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const status = text(formData, "status");
  const allowed = ["active", "paused", "cancelled"];
  if (!id || !allowed.includes(status)) redirect("/admin/subscriptions?error=status");

  await db.subscription.update({ where: { id }, data: { status } });
  back("/admin/subscriptions");
  back("/account");
  redirect("/admin/subscriptions?saved=1");
}

export async function updatePackageAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const price = money(formData, "price");
  if (!id || price === null) redirect("/admin/packages?error=package");

  await db.package.update({
    where: { id },
    data: {
      nameAr: text(formData, "nameAr"),
      description: optionalText(formData, "description"),
      price,
      comparePrice: money(formData, "comparePrice"),
      subscriptionPrice: money(formData, "subscriptionPrice"),
      isActive: flag(formData, "isActive"),
    },
  });

  back("/admin/packages");
  back("/packages");
  redirect("/admin/packages?saved=1");
}

export async function addPackageItemAction(formData: FormData) {
  await requireAdmin();
  const packageId = text(formData, "packageId");
  const variantId = text(formData, "variantId");
  const qty = Number(text(formData, "qty"));
  if (!packageId || !variantId || !Number.isInteger(qty) || qty < 1 || qty > 100) {
    redirect("/admin/packages?error=item");
  }

  const exists = await db.packageItem.findFirst({ where: { packageId, variantId }, select: { id: true } });
  if (exists) {
    await db.packageItem.update({ where: { id: exists.id }, data: { qty } });
  } else {
    const variant = await db.variant.findUnique({ where: { id: variantId }, select: { productId: true } });
    if (!variant) redirect("/admin/packages?error=item");
    await db.packageItem.create({ data: { packageId, variantId, productId: variant.productId, qty } });
  }

  back("/admin/packages");
  back("/packages");
  redirect("/admin/packages?saved=1");
}

export async function deletePackageItemAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  if (!id) redirect("/admin/packages?error=item");

  await db.packageItem.delete({ where: { id } });

  back("/admin/packages");
  back("/packages");
  redirect("/admin/packages?saved=1");
}

export async function updateCategoryAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  if (!id) redirect("/admin/categories?error=category");

  await db.category.update({
    where: { id },
    data: {
      nameAr: text(formData, "nameAr"),
      tagline: optionalText(formData, "tagline"),
      isVisible: flag(formData, "isVisible"),
    },
  });

  back("/admin/categories");
  back("/shop");
  redirect("/admin/categories?saved=1");
}

export async function uploadCategoryImageAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  if (!id) redirect("/admin/categories?error=category");

  const file = formData.get("file");
  if (!(file instanceof File) || file.size === 0) redirect("/admin/categories?error=image");
  if (file.size > 5 * 1024 * 1024) redirect("/admin/categories?error=image-size");
  const ext = IMAGE_EXTENSIONS[file.type];
  if (!ext) redirect("/admin/categories?error=image-type");

  await mkdir(path.join(process.cwd(), "public", "uploads", "categories"), { recursive: true });
  const name = `${randomUUID()}.${ext}`;
  await writeFile(path.join(process.cwd(), "public", "uploads", "categories", name), Buffer.from(await file.arrayBuffer()));
  await db.category.update({ where: { id }, data: { icon: `/uploads/categories/${name}` } });

  back("/admin/categories");
  back("/shop");
  redirect("/admin/categories?saved=1");
}

export async function saveSectionAction(formData: FormData) {
  await requireAdmin();
  const pageSlug = text(formData, "pageSlug");
  const key = text(formData, "key");
  const type = text(formData, "type") || "custom";
  const raw = text(formData, "payload");

  if (!pageSlug || !key) redirect("/admin/content?error=section");

  let payload: unknown;
  try {
    payload = JSON.parse(raw);
  } catch {
    redirect("/admin/content?error=json");
  }

  await db.section.upsert({
    where: { pageSlug_key: { pageSlug, key } },
    update: { type, payload: payload as Prisma.InputJsonValue },
    create: { pageSlug, key, type, payload: payload as Prisma.InputJsonValue, position: 99 },
  });

  back("/admin/content");
  back("/");
  redirect("/admin/content?saved=1");
}

export async function saveFaqAction(formData: FormData) {
  await requireAdmin();
  const id = optionalText(formData, "id");
  const data = {
    scope: text(formData, "scope") || "general",
    question: text(formData, "question"),
    answer: text(formData, "answer"),
    position: Number(text(formData, "position")) || 0,
    isActive: flag(formData, "isActive"),
  };

  if (!data.question || !data.answer) redirect("/admin/content?error=faq");

  if (id) {
    await db.faq.update({ where: { id }, data });
  } else {
    await db.faq.create({ data });
  }

  back("/admin/content");
  back("/faq");
  redirect("/admin/content?saved=1");
}

export async function deleteFaqAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  if (id) await db.faq.delete({ where: { id } });
  back("/admin/content");
  back("/faq");
  redirect("/admin/content?saved=1");
}

export async function saveSettingAction(formData: FormData) {
  await requireAdmin();
  const key = text(formData, "key");
  const group = text(formData, "group") || "general";
  const raw = text(formData, "value");
  if (!key) redirect("/admin/settings?error=key");

  let value: unknown = raw;
  try {
    value = JSON.parse(raw);
  } catch {
    value = raw;
  }

  await db.setting.upsert({
    where: { key },
    update: { value: value as Prisma.InputJsonValue, group },
    create: { key, value: value as Prisma.InputJsonValue, group },
  });

  back("/admin/settings");
  back("/");
  redirect("/admin/settings?saved=1");
}

export async function saveSocialLinksAction(formData: FormData) {
  await requireAdmin();
  const keys = formData.getAll("socialKey").map(String);
  const urls = formData.getAll("socialUrl").map(String);
  if (keys.length !== urls.length) redirect("/admin/settings?error=social");

  for (let index = 0; index < keys.length; index++) {
    const key = `social.${keys[index]}`;
    const url = urls[index].trim();
    if (!url) {
      await db.setting.deleteMany({ where: { key } });
      continue;
    }
    if (!/^https?:\/\//i.test(url)) redirect("/admin/settings?error=social");
    await db.setting.upsert({
      where: { key },
      update: { value: url, group: "contact" },
      create: { key, value: url, group: "contact" },
    });
  }

  back("/admin/settings");
  back("/");
  redirect("/admin/settings?saved=1");
}

const IMAGE_EXTENSIONS: Record<string, string> = {
  "image/jpeg": "jpg",
  "image/png": "png",
  "image/webp": "webp",
};

function productImageDiskPath(url: string) {
  // url starts with /uploads/... ; public/ maps directly to the site root
  return path.join(process.cwd(), "public", url.replace(/^\//, ""));
}

export async function uploadProductImageAction(formData: FormData) {
  await requireAdmin();
  const productId = text(formData, "productId");
  const slug = text(formData, "slug");
  if (!productId) redirect("/admin/products?error=image");

  const file = formData.get("file");
  if (!(file instanceof File) || file.size === 0) redirect(`/admin/products/${productId}?error=image`);
  if (file.size > 5 * 1024 * 1024) redirect(`/admin/products/${productId}?error=image-size`);
  const ext = IMAGE_EXTENSIONS[file.type];
  if (!ext) redirect(`/admin/products/${productId}?error=image-type`);

  await mkdir(path.join(process.cwd(), "public", "uploads", "products"), { recursive: true });
  const name = `${randomUUID()}.${ext}`;
  await writeFile(path.join(process.cwd(), "public", "uploads", "products", name), Buffer.from(await file.arrayBuffer()));

  const last = await db.productImage.findFirst({ where: { productId }, orderBy: { position: "desc" } });
  await db.productImage.create({
    data: {
      productId,
      url: `/uploads/products/${name}`,
      alt: optionalText(formData, "alt"),
      position: (last?.position ?? -1) + 1,
    },
  });

  back("/admin/products");
  if (slug) back(`/shop/p/${slug}`);
  redirect(`/admin/products/${productId}?saved=1`);
}

export async function deleteProductImageAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const productId = text(formData, "productId");
  const slug = text(formData, "slug");
  if (!id || !productId) redirect("/admin/products?error=image");

  const image = await db.productImage.findUnique({ where: { id } });
  if (image) {
    // Drop the file only when no other product row still uses it
    const used = await db.productImage.count({ where: { url: image.url, id: { not: id } } });
    if (used === 0) await unlink(productImageDiskPath(image.url)).catch(() => {});
    await db.productImage.delete({ where: { id } });
  }

  back("/admin/products");
  if (slug) back(`/shop/p/${slug}`);
  redirect(`/admin/products/${productId}?saved=1`);
}

export async function moveProductImageAction(formData: FormData) {
  await requireAdmin();
  const id = text(formData, "id");
  const productId = text(formData, "productId");
  const direction = text(formData, "direction");
  const slug = text(formData, "slug");
  if (!id || !productId || !["up", "down"].includes(direction)) redirect(`/admin/products/${productId}?error=image`);

  const images = await db.productImage.findMany({
    where: { productId },
    orderBy: { position: "asc" },
  });
  const index = images.findIndex((image) => image.id === id);
  const target = direction === "up" ? index - 1 : index + 1;
  if (index >= 0 && target >= 0 && target < images.length) {
    await db.productImage.update({ where: { id: images[index].id }, data: { position: target } });
    await db.productImage.update({ where: { id: images[target].id }, data: { position: index } });
  }

  back("/admin/products");
  if (slug) back(`/shop/p/${slug}`);
  redirect(`/admin/products/${productId}?saved=1`);
}
