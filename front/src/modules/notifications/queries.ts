import "server-only";
import { db } from "@/lib/db";
import { getSessionUser, requireAdmin } from "@/lib/session";
import { SERVICE_LABELS, type ServiceKind } from "@/lib/options";

export type NotificationItem = {
  id: string;
  title: string;
  body: string;
  href: string | null;
  kind: string;
  read: boolean;
  createdAt: Date;
};

// Customer notifications: strictly scoped to the signed-in user's own records.
export async function listMyNotifications(): Promise<NotificationItem[]> {
  const user = await getSessionUser();
  if (!user) return [];

  // Admins/staff have their own stream; never mix the two.
  if (user.role === "admin" || user.role === "staff") return [];

  const rows = await db.notification.findMany({
    where: { userId: user.id },
    orderBy: { createdAt: "desc" },
    take: 30,
    select: { id: true, title: true, body: true, href: true, kind: true, read: true, createdAt: true },
  });

  // Also surface live status from the user's own records so nothing is missed.
  const [orders, quotes, bookings, subscriptions] = await Promise.all([
    db.order.findMany({
      where: { userId: user.id, status: { in: ["confirmed", "shipped", "delivered"] } },
      orderBy: { createdAt: "desc" },
      take: 5,
      select: { id: true, number: true, status: true, createdAt: true },
    }),
    db.quote.findMany({
      where: { userId: user.id, status: { not: "requested" } },
      orderBy: { createdAt: "desc" },
      take: 5,
      select: { id: true, number: true, status: true, createdAt: true },
    }),
    db.booking.findMany({
      where: { userId: user.id, status: { in: ["scheduled", "completed"] } },
      orderBy: { slotStart: "desc" },
      take: 5,
      select: { id: true, status: true, slotStart: true, serviceRequest: { select: { kind: true } } },
    }),
    db.subscription.findMany({
      where: { userId: user.id, status: "active" },
      orderBy: { nextRunAt: "asc" },
      take: 3,
      select: { id: true, nextRunAt: true, package: { select: { nameAr: true } } },
    }),
  ]);

  const orderLabels: Record<string, string> = {
    confirmed: "تم تأكيد طلبك",
    shipped: "طلبك قيد التوصيل",
    delivered: "تم توصيل طلبك",
  };
  const quoteLabels: Record<string, string> = {
    approved: "تم اعتماد عرض السعر",
    rejected: "تم تحديث عرض السعر",
    sent: "تم إرسال عرض السعر",
  };

  const live: NotificationItem[] = [
    ...orders.map((o) => ({
      id: `order-${o.id}`,
      title: orderLabels[o.status] ?? "تحديث على طلبك",
      body: `طلب رقم ${o.number}`,
      href: "/account",
      kind: o.status === "delivered" ? "success" : "order",
      read: true,
      createdAt: o.createdAt,
    })),
    ...quotes.map((q) => ({
      id: `quote-${q.id}`,
      title: quoteLabels[q.status] ?? "تحديث على عرض السعر",
      body: `عرض سعر رقم ${q.number}`,
      href: "/account",
      kind: "quote",
      read: true,
      createdAt: q.createdAt,
    })),
    ...bookings.map((b) => ({
      id: `booking-${b.id}`,
      title: b.status === "completed" ? "اكتملت خدمتك" : "موعد الخدمة قادم",
      body: `خدمة ${b.serviceRequest.kind} — ${new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(b.slotStart)}`,
      href: "/account",
      kind: "service",
      read: true,
      createdAt: b.slotStart,
    })),
    ...subscriptions.map((s) => ({
      id: `sub-${s.id}`,
      title: "اشتراكك الشهري نشط",
      body: `${s.package.nameAr} — الشحنة القادمة ${new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(s.nextRunAt)}`,
      href: "/account",
      kind: "subscription",
      read: true,
      createdAt: s.nextRunAt,
    })),
  ];

  return [...rows, ...live]
    .sort((a, b) => b.createdAt.getTime() - a.createdAt.getTime())
    .slice(0, 30);
}

// Admin notifications: guarded by requireAdmin() — customers can never reach this data.
export async function listAdminNotifications(): Promise<NotificationItem[]> {
  const admin = await requireAdmin();

  // Read markers for derived (live) notifications are stored as bell-* rows.
  const markers = await db.notification.findMany({
    where: { userId: admin.id, id: { startsWith: "bell-" } },
    select: { id: true },
  });
  const readIds = new Set(markers.map((row) => row.id.slice(5)));

  const [pendingOrders, newQuotes, newServices, newLeads, pendingReviews, pendingCompanies] = await Promise.all([
    db.order.findMany({ where: { status: "pending" }, orderBy: { createdAt: "desc" }, take: 8, select: { id: true, number: true, total: true, createdAt: true } }),
    db.quote.findMany({ where: { status: "requested" }, orderBy: { createdAt: "desc" }, take: 8, select: { id: true, number: true, contactName: true, createdAt: true } }),
    db.serviceRequest.findMany({ where: { status: "new" }, orderBy: { createdAt: "desc" }, take: 8, select: { id: true, name: true, kind: true, createdAt: true } }),
    db.lead.findMany({ where: { status: "new" }, orderBy: { createdAt: "desc" }, take: 8, select: { id: true, name: true, createdAt: true } }),
    db.review.findMany({ where: { status: "pending" }, orderBy: { createdAt: "desc" }, take: 8, select: { id: true, name: true, createdAt: true } }),
    db.company.findMany({ where: { status: "pending" }, orderBy: { createdAt: "desc" }, take: 8, select: { id: true, name: true, createdAt: true } }),
  ]);

  const rows: NotificationItem[] = [
    ...pendingOrders.map((o) => ({
      id: `order-${o.id}`,
      title: "طلب جديد بانتظار التأكيد",
      body: `${o.number} — ${new Intl.NumberFormat("ar-SA").format(o.total / 100)} ر.س`,
      href: "/admin/orders",
      kind: "order",
      read: readIds.has(`order-${o.id}`),
      createdAt: o.createdAt,
    })),
    ...newQuotes.map((q) => ({
      id: `quote-${q.id}`,
      title: "عرض سعر جديد",
      body: `${q.number} — ${q.contactName}`,
      href: "/admin/requests",
      kind: "quote",
      read: readIds.has(`quote-${q.id}`),
      createdAt: q.createdAt,
    })),
    ...newServices.map((s) => ({
      id: `service-${s.id}`,
      title: "طلب خدمة جديد",
      body: `${s.name} — ${SERVICE_LABELS[s.kind as ServiceKind] ?? s.kind}`,
      href: "/admin/requests",
      kind: "service",
      read: readIds.has(`service-${s.id}`),
      createdAt: s.createdAt,
    })),
    ...newLeads.map((l) => ({
      id: `lead-${l.id}`,
      title: "رسالة تواصل جديدة",
      body: l.name,
      href: "/admin/requests",
      kind: "lead",
      read: readIds.has(`lead-${l.id}`),
      createdAt: l.createdAt,
    })),
    ...pendingReviews.map((r) => ({
      id: `review-${r.id}`,
      title: "تقييم بانتظار المراجعة",
      body: r.name,
      href: "/admin/content",
      kind: "review",
      read: readIds.has(`review-${r.id}`),
      createdAt: r.createdAt,
    })),
    ...pendingCompanies.map((c) => ({
      id: `company-${c.id}`,
      title: "شركة بانتظار الاعتماد",
      body: c.name,
      href: "/admin/companies",
      kind: "company",
      read: readIds.has(`company-${c.id}`),
      createdAt: c.createdAt,
    })),
  ];

  const stored = await db.notification.findMany({
    where: { id: { not: { startsWith: "bell-" } }, user: { role: { in: ["admin", "staff"] } } },
    orderBy: { createdAt: "desc" },
    take: 30,
    select: { id: true, title: true, body: true, href: true, kind: true, read: true, createdAt: true },
  });

  return [...stored, ...rows]
    .sort((a, b) => b.createdAt.getTime() - a.createdAt.getTime())
    .slice(0, 30);
}

export async function unreadCount(items: NotificationItem[]): Promise<number> {
  return items.filter((item) => !item.read).length;
}
