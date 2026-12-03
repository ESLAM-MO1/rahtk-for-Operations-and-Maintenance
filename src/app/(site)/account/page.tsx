import type { Metadata } from "next";
import Link from "next/link";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { AuthPanel } from "@/components/auth/auth-panel";
import { ProfilePanel } from "@/components/account/profile-panel";
import { CancelSubscriptionButton } from "@/components/account/subscription-actions";
import { logoutAction } from "@/modules/auth/actions";
import { getSessionUser } from "@/lib/session";
import { listUserOrders } from "@/modules/orders/queries";
import { listUserQuotes } from "@/modules/requests/queries";
import { getPointsBalance, listUserBookings, listUserSubscriptions } from "@/modules/points/queries";
import { formatSar } from "@/lib/money";
import { PLACE_LABELS, SERVICE_LABELS, type PlaceType, type ServiceKind } from "@/lib/options";
import { ChevronLeft, FileSignature } from "lucide-react";
import { ENTITY_LABELS, QUOTE_STATUS_LABELS, type EntityType, type QuoteStatus } from "@/lib/labels";

export const metadata: Metadata = {
  title: "حسابي",
};

export const dynamic = "force-dynamic";

const statusLabels: Record<string, string> = {
  pending: "بانتظار التأكيد",
  confirmed: "مؤكد",
  shipped: "قيد التوصيل",
  delivered: "تم التوصيل",
  cancelled: "ملغي",
};

export default async function AccountPage() {
  const user = await getSessionUser();

  if (!user) {
    return (
      <div className="mx-auto max-w-md space-y-8 px-4 py-16">
        <div className="text-center">
          <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">حسابي</p>
          <h1 className="mt-2 text-3xl font-bold">حسابي</h1>
          <p className="mt-2 text-sm text-muted-foreground">سجل دخولك أو أنشئ حساباً لمتابعة طلباتك وعروض الجملة.</p>
        </div>
        <div className="rounded-xl border border-border bg-card p-6 shadow-sm">
          <AuthPanel />
        </div>
      </div>
    );
  }

  const orders = await listUserOrders(user.id);
  const quotes = await listUserQuotes(user.id);
  const isAdmin = user.role === "admin" || user.role === "staff";
  const [points, subscriptions, bookings] = await Promise.all([
    getPointsBalance(user.id),
    listUserSubscriptions(user.id),
    listUserBookings(user.id),
  ]);
  const activeSubscriptions = subscriptions.filter((item) => item.status === "active");
  const upcomingBookings = bookings.filter((item) => item.status === "scheduled");

  return (
    <div className="mx-auto max-w-7xl space-y-12 px-4 py-10">
      <header className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-border bg-card p-6 shadow-sm">
        <div>
          <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">حسابي</p>
          <h1 className="mt-1 text-2xl font-bold">أهلاً {user.name}</h1>
          <p className="mt-1 text-sm text-muted-foreground" dir="ltr">{user.email}</p>
          {user.company ? (
            <p className="mt-1 text-xs text-muted-foreground">
              حساب المنشأة: {user.company.name} —{" "}
              {user.company.status === "approved"
                ? "معتمد، أسعار الجملة مفعّلة"
                : user.company.status === "rejected"
                  ? "مرفوض، تواصل معنا لمعرفة السبب"
                  : "بانتظار اعتماد الإدارة"}
            </p>
          ) : null}
          <p className="mt-1 text-xs font-semibold text-primary">نقاطك: {points} نقطة</p>
          <p className="mt-0.5 text-xs text-muted-foreground">
            تربح 1 نقطة عن كل 10 ر.س عند تسليم طلبك، وكل نقطة تخصم 1 ر.س من طلبك التالي.{" "}
            <Link href="/cart" className="text-primary underline underline-offset-4">استبدل نقاطك</Link>
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          {isAdmin ? <Button variant="outline" render={<Link href="/admin" />}>لوحة التحكم</Button> : null}
          <form action={logoutAction}>
            <Button type="submit" variant="outline">تسجيل الخروج</Button>
          </form>
        </div>
      </header>

      <ProfilePanel
        profile={{ name: user.name, email: user.email, phone: user.phone, avatarUrl: user.avatarUrl }}
      />

      <section>
        <h2 className="mb-4 text-lg font-bold">طلباتي</h2>
        {orders.length === 0 ? (
          <div className="rounded-xl border border-dashed py-12 text-center text-sm text-muted-foreground">
            ما عندك طلبات بعد.{" "}
            <Link href="/shop" className="font-semibold text-primary underline underline-offset-4 hover:text-primary/80">ابدأ التسوق</Link>
          </div>
        ) : (
          <div className="space-y-3">
            {orders.map((order) => (
              <div key={order.id} className="rounded-xl border border-border bg-card p-4 shadow-sm">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div>
                    <p className="text-sm font-bold">طلب {order.number}</p>
                    <p className="mt-0.5 text-xs text-muted-foreground">
                      {new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(order.createdAt)}
                    </p>
                  </div>
                  <Badge variant="outline">{statusLabels[order.status] ?? order.status}</Badge>
                  <p className="text-sm font-semibold tabular-nums text-primary">{formatSar(order.total)}</p>
                </div>
                <ul className="mt-3 space-y-1 border-t border-border pt-3 text-xs text-muted-foreground">
                  {order.items.map((item) => (
                    <li key={item.id}>
                      {item.nameAr} × {item.qty}
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </div>
        )}
      </section>

      <section>
        <div className="mb-4 flex items-center justify-between gap-3">
          <h2 className="text-lg font-bold">عروض الأسعار والمحادثات</h2>
          {quotes.length > 0 ? (
            <Link href="/quote" className="text-sm font-medium text-primary hover:underline underline-offset-4">
              طلب عرض جديد
            </Link>
          ) : null}
        </div>
        {quotes.length === 0 ? (
          <div className="rounded-xl border border-dashed py-12 text-center text-sm text-muted-foreground">
            ما عندك طلبات عرض سعر بعد.{" "}
            <Link href="/quote" className="font-semibold text-primary underline underline-offset-4 hover:text-primary/80">
              اطلب عرض سعر
            </Link>
          </div>
        ) : (
          <div className="space-y-3">
            {quotes.map((quote) => (
              <Link
                key={quote.id}
                href={`/account/quotes/${quote.number}`}
                className="block rounded-xl border border-border bg-card p-4 shadow-sm transition-colors hover:border-primary/40 hover:bg-secondary/30"
              >
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <p className="text-sm font-bold">
                      عرض السعر <span dir="ltr">{quote.number}</span>
                    </p>
                    <p className="mt-0.5 text-xs text-muted-foreground">
                      {ENTITY_LABELS[quote.placeType as EntityType] ?? quote.placeType}
                      {quote.entityName ? ` — ${quote.entityName}` : ""} ·{" "}
                      {new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(quote.createdAt)}
                    </p>
                  </div>
                  <div className="flex items-center gap-2">
                    {quote.contract ? (
                      <Badge variant="outline" className="border-primary/40 text-primary">
                        <FileSignature className="size-3" />
                        عقد
                      </Badge>
                    ) : null}
                    <Badge variant="outline">{QUOTE_STATUS_LABELS[quote.status as QuoteStatus] ?? quote.status}</Badge>
                    <ChevronLeft className="size-4 text-muted-foreground" />
                  </div>
                </div>
                {quote.messages.length > 0 ? (
                  <p className="mt-3 truncate border-t border-border pt-3 text-xs text-muted-foreground">
                    آخر رسالة: {quote.messages[0].body}
                  </p>
                ) : null}
              </Link>
            ))}
          </div>
        )}
      </section>

      {activeSubscriptions.length > 0 ? (
        <section>
          <h2 className="mb-4 text-lg font-bold">اشتراكاتي الشهرية</h2>
          <div className="space-y-3">
            {activeSubscriptions.map((item) => (
              <div key={item.id} className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-border bg-card p-4 shadow-sm">
                <div>
                  <p className="text-sm font-bold">{item.package.nameAr}</p>
                  <p className="mt-0.5 text-xs text-muted-foreground">
                    الشحنة القادمة: {new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(item.nextRunAt)}
                  </p>
                </div>
                <div className="flex items-center gap-3">
                  <p className="text-sm font-semibold tabular-nums">{formatSar(item.price)} / شهر</p>
                  <CancelSubscriptionButton subscriptionId={item.id} />
                </div>
              </div>
            ))}
          </div>
        </section>
      ) : null}

      {upcomingBookings.length > 0 ? (
        <section>
          <h2 className="mb-4 text-lg font-bold">مواعيد الخدمة القادمة</h2>
          <div className="space-y-3">
            {upcomingBookings.map((booking) => (
              <div key={booking.id} className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-border bg-card p-4 shadow-sm">
                <div>
                  <p className="text-sm font-bold">
                    {SERVICE_LABELS[booking.serviceRequest.kind as ServiceKind] ?? booking.serviceRequest.kind} —{" "}
                    {PLACE_LABELS[booking.serviceRequest.placeType as PlaceType] ?? booking.serviceRequest.placeType}
                  </p>
                  <p className="mt-0.5 text-xs text-muted-foreground">{booking.serviceRequest.city}</p>
                </div>
                <p className="text-sm font-semibold tabular-nums text-primary">
                  {new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(booking.slotStart)}
                </p>
              </div>
            ))}
          </div>
        </section>
      ) : null}
    </div>
  );
}
