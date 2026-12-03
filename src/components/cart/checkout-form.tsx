"use client";

import * as React from "react";
import Link from "next/link";
import { CheckCircle2, Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field } from "@/components/forms/field";
import { useCart } from "@/lib/cart";
import { formatSar } from "@/lib/money";
import { HALALAS_PER_POINT } from "@/lib/points";
import { placeOrder, type OrderState } from "@/modules/requests/actions";
import { startCardPayment } from "@/modules/payments/actions";

type CheckoutFormProps = {
  defaults: { name: string; phone: string; email: string };
  shippingFlat: number;
  freeThreshold: number;
  paymentStatus?: string;
  orderNumber?: string;
  pointsBalance: number;
};

export function CheckoutForm({ defaults, shippingFlat, freeThreshold, paymentStatus, orderNumber, pointsBalance }: CheckoutFormProps) {
  const { lines, ready, subtotal, clear } = useCart();
  const [pending, startTransition] = React.useTransition();
  const [result, setResult] = React.useState<OrderState | null>(null);
  const [paymentError, setPaymentError] = React.useState<string | null>(null);
  const [payment, setPayment] = React.useState<"cod" | "transfer" | "card">("cod");
  const [pointsToUse, setPointsToUse] = React.useState(0);

  const shipping = subtotal >= freeThreshold ? 0 : shippingFlat;
  const total = subtotal + shipping;
  const maxPoints = Math.min(pointsBalance, Math.floor(total / HALALAS_PER_POINT));
  const usedPoints = Math.max(0, Math.min(pointsToUse, maxPoints));
  const pointsDiscount = usedPoints * HALALAS_PER_POINT;
  const payable = total - pointsDiscount;

  function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    const payload = {
      name: String(data.get("name") ?? ""),
      phone: String(data.get("phone") ?? ""),
      email: String(data.get("email") ?? ""),
      city: String(data.get("city") ?? ""),
      district: String(data.get("district") ?? ""),
      street: String(data.get("street") ?? ""),
      details: String(data.get("details") ?? ""),
      note: String(data.get("note") ?? ""),
      paymentMethod: payment,
      pointsToUse: usedPoints,
      items: lines.map((line) => ({ variantId: line.variantId, qty: line.qty })),
    };

    setPaymentError(null);
    startTransition(async () => {
      try {
        const response = await placeOrder(payload);
        if (response.ok && payment === "card") {
          const gateway = await startCardPayment(response.number ?? "");
          if (gateway.ok && gateway.url) {
            clear();
            window.location.href = gateway.url;
            return;
          }
          setPaymentError(gateway.message ?? "تعذر بدء الدفع الإلكتروني");
          return;
        }
        setResult(response);
        if (response.ok) {
          clear();
          setPointsToUse(0);
        }
      } catch {
        setResult({ ok: false, message: "تعذر إتمام الطلب، تأكد من توفر المنتجات وحاول مرة أخرى." });
      }
    });
  }

  if (!ready) return <div className="h-40 bg-secondary/50" />;

  if (result?.ok) {
    return (
      <div className="py-16 text-center">
        <CheckCircle2 className="mx-auto size-10 text-foreground/60" strokeWidth={1.4} />
        <h2 className="mt-4 text-xl font-medium">تم تأكيد طلبك</h2>
        <p className="mt-2 text-sm text-muted-foreground">{result.message}</p>
        <p className="mt-1 text-sm font-medium">رقم الطلب: {result.number}</p>
        <div className="mt-6 flex justify-center gap-3">
          <Button render={<Link href="/shop" />}>متابعة التسوق</Button>
          <Button variant="outline" render={<Link href="/account" />}>طلباتي</Button>
        </div>
      </div>
    );
  }

  if (lines.length === 0) {
    return (
      <div className="py-16 text-center">
        <p className="font-medium">ما فيه منتجات للطلب</p>
        <p className="mt-1 text-sm text-muted-foreground">أضف منتجات للسلة أولاً.</p>
        <Button className="mt-4" render={<Link href="/shop" />}>تصفح المتجر</Button>
      </div>
    );
  }

  return (
    <>
      {paymentStatus === "success" ? (
        <div className="mb-6 rounded-xl border border-primary/20 bg-primary/5 px-5 py-4 text-sm font-medium text-primary">
          تم استلام الدفع بنجاح{orderNumber ? ` للطلب ${orderNumber}` : ""}. شكراً لك.
        </div>
      ) : null}
      {paymentStatus === "failed" || paymentError ? (
        <div className="mb-6 border-s-2 border-destructive bg-destructive/5 px-4 py-3 text-sm text-destructive">
          {paymentError ?? "لم يتم تأكيد الدفع. راجع طلبك أو تواصل معنا."}
        </div>
      ) : null}
      <form onSubmit={handleSubmit} className="grid gap-12 lg:grid-cols-[1.5fr_1fr]">
      <div className="space-y-5">
        <h2 className="border-b pb-3 font-medium">بيانات التوصيل</h2>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="الاسم" htmlFor="name">
            <Input id="name" name="name" required defaultValue={defaults.name} />
          </Field>
          <Field label="رقم الجوال" htmlFor="phone">
            <Input id="phone" name="phone" required inputMode="numeric" placeholder="05xxxxxxxx" defaultValue={defaults.phone} />
          </Field>
        </div>
        <Field label="البريد الإلكتروني" htmlFor="email" hint="نرسل لك تأكيد الطلب والفاتورة">
          <Input id="email" name="email" type="email" dir="ltr" required defaultValue={defaults.email} />
        </Field>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="المدينة" htmlFor="city">
            <Input id="city" name="city" required defaultValue="الرياض" />
          </Field>
          <Field label="الحي" htmlFor="district">
            <Input id="district" name="district" required />
          </Field>
        </div>
        <Field label="الشارع" htmlFor="street">
          <Input id="street" name="street" required />
        </Field>
        <Field label="تفاصيل العنوان" htmlFor="details" hint="رقم المبنى، الدور، علامة قريبة">
          <Input id="details" name="details" />
        </Field>
        <Field label="ملاحظات على الطلب" htmlFor="note" hint="اختياري">
          <Textarea id="note" name="note" rows={3} />
        </Field>

        <div className="space-y-2 border-t pt-5">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <p className="text-sm font-medium">استبدال النقاط</p>
            <p className="text-xs text-muted-foreground">رصيدك: {pointsBalance} نقطة — النقطة = 1 ر.س</p>
          </div>
          <Field
            label="عدد النقاط المستخدمة"
            htmlFor="pointsToUse"
            hint={maxPoints === 0 ? "رصيدك لا يكفي أو الإجمالي أقل من نقطة واحدة" : `متاح حتى ${maxPoints} نقطة`}
          >
            <Input
              id="pointsToUse"
              name="pointsToUse"
              type="number"
              min={0}
              max={maxPoints}
              value={pointsToUse}
              onChange={(event) => setPointsToUse(Math.max(0, Math.min(Number(event.target.value) || 0, maxPoints)))}
              dir="ltr"
            />
          </Field>
        </div>

        <div className="space-y-3 border-t pt-5">
          <p className="text-sm font-medium">طريقة الدفع</p>
          <label className="flex cursor-pointer items-start gap-3 border p-4 has-checked:border-foreground">
            <input
              type="radio"
              name="paymentMethod"
              value="cod"
              checked={payment === "cod"}
              onChange={() => setPayment("cod")}
              className="mt-1 accent-foreground"
            />
            <span>
              <span className="block text-sm font-medium">الدفع عند الاستلام</span>
              <span className="block text-xs text-muted-foreground">تدفع نقداً أو بالشبكة للمندوب.</span>
            </span>
          </label>
          <label className="flex cursor-pointer items-start gap-3 border p-4 has-checked:border-foreground">
            <input
              type="radio"
              name="paymentMethod"
              value="transfer"
              checked={payment === "transfer"}
              onChange={() => setPayment("transfer")}
              className="mt-1 accent-foreground"
            />
            <span>
              <span className="block text-sm font-medium">تحويل بنكي</span>
              <span className="block text-xs text-muted-foreground">نرسل بيانات الحساب بعد تأكيد الطلب.</span>
            </span>
          </label>
          <label className="flex cursor-pointer items-start gap-3 border p-4 has-checked:border-foreground">
            <input
              type="radio"
              name="paymentMethod"
              value="card"
              checked={payment === "card"}
              onChange={() => setPayment("card")}
              className="mt-1 accent-foreground"
            />
            <span>
              <span className="block text-sm font-medium">دفع إلكتروني بالبطاقة</span>
              <span className="block text-xs text-muted-foreground">مدى، Visa، Mastercard — عبر بوابة دفع آمنة.</span>
            </span>
          </label>
        </div>
      </div>

      <aside className="h-fit lg:sticky lg:top-40">
        <h2 className="border-b pb-3 font-medium">ملخص الطلب</h2>
        <ul className="max-h-64 space-y-2 overflow-y-auto py-4 text-sm">
          {lines.map((line) => (
            <li key={line.variantId} className="flex justify-between gap-3">
              <span className="text-muted-foreground">
                {line.nameAr} <span className="text-xs">× {line.qty}</span>
              </span>
              <span className="shrink-0 tabular-nums">{formatSar(line.unitPrice * line.qty)}</span>
            </li>
          ))}
        </ul>
        <dl className="space-y-3 border-t pt-4 text-sm">
          <div className="flex justify-between">
            <dt className="text-muted-foreground">المجموع</dt>
            <dd className="tabular-nums">{formatSar(subtotal)}</dd>
          </div>
          <div className="flex justify-between">
            <dt className="text-muted-foreground">التوصيل</dt>
            <dd className="tabular-nums">{shipping === 0 ? "مجاني" : formatSar(shipping)}</dd>
          </div>
          {pointsDiscount > 0 ? (
            <div className="flex justify-between text-primary">
              <dt>خصم النقاط ({usedPoints})</dt>
              <dd className="tabular-nums">-{formatSar(pointsDiscount)}</dd>
            </div>
          ) : null}
          <div className="flex justify-between border-t pt-3 text-base font-medium">
            <dt>الإجمالي بعد الخصم</dt>
            <dd className="tabular-nums">{formatSar(payable)}</dd>
          </div>
        </dl>
        {result && !result.ok ? (
          <p className="mt-4 border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">
            {result.message}
          </p>
        ) : null}
        <Button type="submit" size="lg" className="mt-6 w-full" disabled={pending}>
          {pending ? <Loader2 className="size-4 animate-spin" /> : null}
          {pending ? "جاري تأكيد الطلب..." : "تأكيد الطلب"}
        </Button>
      </aside>
      </form>
    </>
  );
}
