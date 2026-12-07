import Link from "next/link";
import { ArrowLeft, ClipboardList, FileText, Package, ShoppingCart, Wallet } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { adminStats, adminOrders } from "@/modules/admin/queries";
import { formatSar } from "@/lib/money";

export const dynamic = "force-dynamic";

export default async function AdminDashboard() {
  const [stats, orders] = await Promise.all([adminStats(), adminOrders()]);

  const cards = [
    { label: "إجمالي المبيعات", value: formatSar(stats.revenue), icon: Wallet, href: "/admin/orders" },
    { label: "طلبات بانتظار التأكيد", value: String(stats.pendingOrders), icon: ShoppingCart, href: "/admin/orders" },
    { label: "عروض سعر مفتوحة", value: String(stats.quotes), icon: FileText, href: "/admin/requests" },
    { label: "طلبات خدمة جديدة", value: String(stats.newServices), icon: ClipboardList, href: "/admin/requests" },
    { label: "رسائل تواصل جديدة", value: String(stats.leads), icon: ClipboardList, href: "/admin/requests" },
    { label: "منتجات نشطة", value: String(stats.products), icon: Package, href: "/admin/products" },
  ];

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">نظرة عامة</h1>
        <p className="text-sm text-muted-foreground">ملخص حركة المتجر والطلبات الواردة.</p>
      </div>

      <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
        {cards.map((card) => (
          <Link key={card.label} href={card.href} className="rounded-xl border bg-card p-5 transition-colors hover:border-primary/40">
            <card.icon className="size-5 text-primary" />
            <p className="mt-3 text-2xl font-bold tabular-nums">{card.value}</p>
            <p className="text-xs text-muted-foreground">{card.label}</p>
          </Link>
        ))}
      </div>

      <section className="rounded-xl border bg-card">
        <div className="flex items-center justify-between border-b px-5 py-3">
          <h2 className="font-semibold">أحدث الطلبات</h2>
          <Link href="/admin/orders" className="inline-flex items-center gap-1 text-sm text-primary hover:underline">
            الكل
            <ArrowLeft className="size-3.5" />
          </Link>
        </div>
        {orders.length === 0 ? (
          <p className="p-5 text-sm text-muted-foreground">ما فيه طلبات بعد.</p>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full min-w-140 text-sm">
              <thead className="bg-muted/50 text-xs text-muted-foreground">
                <tr>
                  <th className="px-4 py-2.5 text-start font-medium">الرقم</th>
                  <th className="px-4 py-2.5 text-start font-medium">العميل</th>
                  <th className="px-4 py-2.5 text-start font-medium">المنتجات</th>
                  <th className="px-4 py-2.5 text-start font-medium">الإجمالي</th>
                  <th className="px-4 py-2.5 text-start font-medium">الحالة</th>
                </tr>
              </thead>
              <tbody>
                {orders.slice(0, 8).map((order) => (
                  <tr key={order.id} className="border-t">
                    <td className="px-4 py-3 font-medium">{order.number}</td>
                    <td className="px-4 py-3 text-muted-foreground">{order.user?.name ?? "زائر"}</td>
                    <td className="px-4 py-3 text-muted-foreground">{order.items.length}</td>
                    <td className="px-4 py-3 tabular-nums">{formatSar(order.total)}</td>
                    <td className="px-4 py-3"><Badge variant="outline">{order.status}</Badge></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </div>
  );
}
