import "server-only";
import { db } from "@/lib/db";

export async function adminStats() {
  const [orders, pendingOrders, quotes, newServices, leads, products, revenue] = await Promise.all([
    db.order.count(),
    db.order.count({ where: { status: "pending" } }),
    db.quote.count({ where: { status: "requested" } }),
    db.serviceRequest.count({ where: { status: "new" } }),
    db.lead.count({ where: { status: "new" } }),
    db.product.count({ where: { isActive: true } }),
    db.order.aggregate({ where: { status: { not: "cancelled" } }, _sum: { total: true } }),
  ]);

  return {
    orders,
    pendingOrders,
    quotes,
    newServices,
    leads,
    products,
    revenue: revenue._sum.total ?? 0,
  };
}

export async function adminOrders() {
  return db.order.findMany({
    orderBy: { createdAt: "desc" },
    take: 100,
    include: {
      items: true,
      user: { select: { name: true, phone: true, email: true } },
      dispatches: true,
    },
  });
}

export async function adminProducts(q = "") {
  const query = q.trim();
  return db.product.findMany({
    where: query
      ? {
          OR: [
            { nameAr: { contains: query, mode: "insensitive" as const } },
            { slug: { contains: query, mode: "insensitive" as const } },
            { subcategory: { nameAr: { contains: query, mode: "insensitive" as const } } },
            { subcategory: { category: { nameAr: { contains: query, mode: "insensitive" as const } } } },
          ],
        }
      : undefined,
    orderBy: { nameAr: "asc" },
    include: {
      subcategory: { include: { category: true } },
      variants: { orderBy: { retailPrice: "asc" } },
    },
  });
}

export async function adminSubcategories() {
  return db.subcategory.findMany({
    orderBy: [{ position: "asc" }, { nameAr: "asc" }],
    include: { category: { select: { nameAr: true } } },
  });
}

export async function adminProduct(id: string) {
  return db.product.findUnique({
    where: { id },
    include: {
      subcategory: { include: { category: true } },
      variants: { orderBy: { size: "asc" } },
      images: { orderBy: { position: "asc" } },
    },
  });
}

export async function adminQuotes() {
  return db.quote.findMany({ orderBy: { createdAt: "desc" }, take: 100 });
}

export async function adminServiceRequests() {
  return db.serviceRequest.findMany({ orderBy: { createdAt: "desc" }, take: 100 });
}

export async function adminLeads() {
  return db.lead.findMany({ orderBy: { createdAt: "desc" }, take: 100 });
}

export async function adminPendingReviews() {
  return db.review.findMany({
    where: { status: "pending" },
    orderBy: { createdAt: "desc" },
    take: 100,
    include: { product: { select: { nameAr: true, slug: true } } },
  });
}

export async function adminCompanies() {
  return db.company.findMany({
    orderBy: { createdAt: "desc" },
    include: { users: { select: { name: true, phone: true } }, _count: { select: { orders: true } } },
  });
}

export async function adminUsers() {
  return db.user.findMany({
    orderBy: { createdAt: "desc" },
    take: 200,
    select: {
      id: true,
      name: true,
      phone: true,
      role: true,
      createdAt: true,
      company: { select: { name: true, status: true } },
      _count: { select: { orders: true, subscriptions: true } },
    },
  });
}

export async function adminSubscriptions() {
  return db.subscription.findMany({
    orderBy: { createdAt: "desc" },
    take: 100,
    include: { user: { select: { name: true, phone: true } }, package: { select: { nameAr: true } } },
  });
}

export async function adminSections() {
  return db.section.findMany({ orderBy: [{ pageSlug: "asc" }, { position: "asc" }] });
}

export async function adminFaqs() {
  return db.faq.findMany({ orderBy: [{ scope: "asc" }, { position: "asc" }] });
}

export async function adminSettings() {
  return db.setting.findMany({ orderBy: [{ group: "asc" }, { key: "asc" }] });
}

export async function adminPackages() {
  return db.package.findMany({
    orderBy: { position: "asc" },
    include: { items: { include: { product: { select: { nameAr: true } }, variant: true } } },
  });
}

// Flat variant options for the package-item picker
export async function adminPackageItemOptions() {
  return db.product.findMany({
    where: { isActive: true },
    orderBy: { nameAr: "asc" },
    select: {
      id: true,
      nameAr: true,
      variants: { orderBy: [{ size: "asc" }, { scent: "asc" }], select: { id: true, size: true, scent: true } },
    },
  });
}

export async function adminCategories() {
  return db.category.findMany({
    orderBy: { position: "asc" },
    include: { _count: { select: { subcategories: true } } },
  });
}
