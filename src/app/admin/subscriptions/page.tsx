import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { selectClass } from "@/components/forms/field";
import { adminSubscriptions } from "@/modules/admin/queries";
import { updateSubscriptionStatusAction } from "@/modules/admin/actions";
import { formatSar } from "@/lib/money";

export const dynamic = "force-dynamic";

const statusLabels: Record<string, string> = {
  active: "نشط",
  paused: "موقوف",
  cancelled: "ملغي",
};

export default async function AdminSubscriptionsPage() {
  const subscriptions = await adminSubscriptions();
  const activeCount = subscriptions.filter((item) => item.status === "active").length;

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold">الاشتراكات الشهرية</h1>
        <p className="text-sm text-muted-foreground">
          {activeCount} اشتراك نشط من {subscriptions.length} — جهّز شحنة كل شهر حتى تاريخ التجديد.
        </p>
      </div>

      {subscriptions.length === 0 ? (
        <p className="rounded-xl border border-dashed p-6 text-sm text-muted-foreground">
          لا توجد اشتراكات بعد — يشترك العملاء من صفحة الباقة.
        </p>
      ) : (
        <div className="space-y-3">
          {subscriptions.map((item) => (
            <div key={item.id} className="rounded-xl border bg-card p-4">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                  <p className="font-semibold">{item.package.nameAr}</p>
                  <p className="text-xs text-muted-foreground">
                    {item.user.name} ({item.user.phone}) · التجديد القادم:{" "}
                    {new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(item.nextRunAt)}
                  </p>
                </div>
                <div className="flex items-center gap-3">
                  <p className="text-sm tabular-nums">{formatSar(item.price)}</p>
                  <Badge variant={item.status === "active" ? "default" : "outline"}>
                    {statusLabels[item.status] ?? item.status}
                  </Badge>
                  <form action={updateSubscriptionStatusAction} className="flex items-center gap-2">
                    <input type="hidden" name="id" value={item.id} />
                    <select name="status" defaultValue={item.status} className={selectClass + " h-9 w-28"}>
                      {Object.entries(statusLabels).map(([value, label]) => (
                        <option key={value} value={value}>{label}</option>
                      ))}
                    </select>
                    <Button type="submit" size="sm" variant="outline">تحديث</Button>
                  </form>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
