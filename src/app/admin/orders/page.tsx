import { Button } from "@/components/ui/button";
import { adminOrders } from "@/modules/admin/queries";
import { updateOrderStatusAction } from "@/modules/admin/actions";
import { selectClass } from "@/components/forms/field";
import { formatSar } from "@/lib/money";
import { formatNationalAddress, normalizeAddressSnapshot } from "@/lib/national-address";
import { sendOrderToShippingAction } from "@/modules/shipping/actions";
import { Truck } from "lucide-react";

export const dynamic = "force-dynamic";

const statuses = [
  { value: "pending", label: "بانتظار التأكيد" },
  { value: "confirmed", label: "مؤكد" },
  { value: "shipped", label: "قيد التوصيل" },
  { value: "delivered", label: "تم التوصيل" },
  { value: "cancelled", label: "ملغي" },
];

export default async function AdminOrdersPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const params = await searchParams;
  const pick = (key: string) => (typeof params[key] === "string" ? (params[key] as string) : "");
  const orders = await adminOrders();

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-bold">الطلبات</h1>
        <p className="text-sm text-muted-foreground">{orders.length} طلب. حدّث الحالة بعد التواصل مع العميل، وأرسل الطلب لمنصة شحن راحتك.</p>
      </div>

      {pick("shipping_sent") ? (
        <p className="rounded-lg border border-primary/30 bg-primary/5 px-4 py-3 text-sm text-primary">
          تم إرسال الطلب إلى منصة شحن راحتك — رقم التتبع{" "}
          <a
            className="font-bold underline underline-offset-2"
            href={`https://rahtk.net/pages/tracking.php?code=${encodeURIComponent(pick("shipping_sent"))}`}
            target="_blank"
            rel="noopener noreferrer"
            dir="ltr"
          >
            {pick("shipping_sent")}
          </a>
        </p>
      ) : null}
      {pick("shipping_error") ? (
        <p className="rounded-lg border border-destructive/30 bg-destructive/5 px-4 py-3 text-sm text-destructive">
          تعذّر إرسال الطلب للشحن: {pick("shipping_error")}
        </p>
      ) : null}

      {orders.length === 0 ? (
        <div className="rounded-xl border border-dashed p-10 text-center text-sm text-muted-foreground">
          ما فيه طلبات بعد.
        </div>
      ) : (
        <div className="space-y-3">
          {orders.map((order) => {
            const address = normalizeAddressSnapshot(order.addressSnapshot);
            return (
              <div key={order.id} className="rounded-xl border bg-card p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div>
                    <p className="font-semibold">{order.number}</p>
                    <p className="text-xs text-muted-foreground">
                      {new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(order.createdAt)}
                    </p>
                  </div>
                  <div className="text-sm">
                    <p>{order.user?.name ?? (typeof address.name === "string" && address.name ? address.name : "زائر")}</p>
                    <p className="text-xs text-muted-foreground">
                      {order.user?.phone ?? (typeof address.phone === "string" ? address.phone : "")}
                    </p>
                    <p className="max-w-md text-xs leading-5 text-muted-foreground">
                      {address.buildingNumber || address.postalCode || address.shortAddress
                        ? formatNationalAddress(address)
                        : `${address.city ?? ""} — ${address.district ?? ""}`}
                    </p>
                  </div>
                  <div className="text-sm">
                    <p className="font-semibold tabular-nums">{formatSar(order.total)}</p>
                    <p className="text-xs text-muted-foreground">{order.paymentMethod === "cod" ? "عند الاستلام" : "تحويل بنكي"}</p>
                  </div>
                  <form action={updateOrderStatusAction} className="flex items-center gap-2">
                    <input type="hidden" name="id" value={order.id} />
                    <select name="status" defaultValue={order.status} className={selectClass + " h-9 w-40"}>
                      {statuses.map((status) => (
                        <option key={status.value} value={status.value}>{status.label}</option>
                      ))}
                    </select>
                    <Button type="submit" size="sm" variant="outline">تحديث</Button>
                  </form>
                </div>
                <ul className="mt-3 flex flex-wrap gap-x-4 gap-y-1 border-t pt-3 text-xs text-muted-foreground">
                  {order.items.map((item) => (
                    <li key={item.id}>{item.nameAr} × {item.qty}</li>
                  ))}
                </ul>

                <div className="mt-3 flex flex-wrap items-center justify-between gap-2 rounded-lg bg-secondary/40 px-3 py-2">
                  {order.dispatches[0] ? (
                    <p className="text-xs text-muted-foreground">
                      أُرسل لشحن راحتك —{" "}
                      <a
                        className="font-semibold text-primary underline underline-offset-2"
                        href={`https://rahtk.net/pages/tracking.php?code=${encodeURIComponent(order.dispatches[0].trackingCode)}`}
                        target="_blank"
                        rel="noopener noreferrer"
                        dir="ltr"
                      >
                        {order.dispatches[0].trackingCode}
                      </a>
                    </p>
                  ) : (
                    <>
                      <p className="text-xs text-muted-foreground">لم يُرسل لمنصة الشحن بعد.</p>
                      <form action={sendOrderToShippingAction}>
                        <input type="hidden" name="orderId" value={order.id} />
                        <Button type="submit" size="sm" variant="outline">
                          <Truck className="size-4" />
                          إرسال لشحن راحتك
                        </Button>
                      </form>
                    </>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
