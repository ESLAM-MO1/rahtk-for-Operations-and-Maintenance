"use client";

import { useState, useTransition } from "react";
import { CreditCard, Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Field } from "@/components/forms/field";
import { formatSar } from "@/lib/money";
import { orderPackageWithCard } from "@/modules/packages/actions";

type Props = {
  packageId: string;
  packageName: string;
  price: number;
  defaults: { name: string; phone: string; email: string };
};

export function PackageOrderForm({ packageId, packageName, price, defaults }: Props) {
  const [pending, startTransition] = useTransition();
  const [error, setError] = useState<string | null>(null);

  function submit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    const data = new FormData(event.currentTarget);
    startTransition(async () => {
      const result = await orderPackageWithCard({
        packageId,
        name: String(data.get("name") ?? ""),
        phone: String(data.get("phone") ?? ""),
        email: String(data.get("email") ?? ""),
        city: String(data.get("city") ?? "الرياض"),
        district: String(data.get("district") ?? ""),
        street: String(data.get("street") ?? ""),
      });
      if (result.ok && result.url) {
        window.location.href = result.url;
        return;
      }
      setError(result.message ?? "تعذر إتمام الطلب");
    });
  }

  return (
    <form onSubmit={submit} className="space-y-5 rounded-2xl border border-border bg-card p-6 shadow-sm">
      <div className="flex items-center justify-between gap-3 border-b border-border pb-4">
        <div>
          <p className="text-sm font-semibold">اطلب الباقة أونلاين</p>
          <p className="text-xs text-muted-foreground">{packageName}</p>
        </div>
        <p className="text-lg font-bold tabular-nums text-primary">{formatSar(price)}</p>
      </div>

      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="الاسم" htmlFor="pkg-name">
          <Input id="pkg-name" name="name" required defaultValue={defaults.name} />
        </Field>
        <Field label="رقم الجوال" htmlFor="pkg-phone" hint="للتواصل بخصوص التوصيل">
          <Input id="pkg-phone" name="phone" required inputMode="numeric" defaultValue={defaults.phone} />
        </Field>
      </div>
      <Field label="البريد الإلكتروني" htmlFor="pkg-email" hint="نرسل لك تأكيد الطلب والفاتورة">
        <Input id="pkg-email" name="email" type="email" dir="ltr" required defaultValue={defaults.email} />
      </Field>
      <div className="grid gap-4 sm:grid-cols-3">
        <Field label="المدينة" htmlFor="pkg-city">
          <Input id="pkg-city" name="city" required defaultValue="الرياض" />
        </Field>
        <Field label="الحي" htmlFor="pkg-district">
          <Input id="pkg-district" name="district" required />
        </Field>
        <Field label="الشارع" htmlFor="pkg-street">
          <Input id="pkg-street" name="street" required />
        </Field>
      </div>

      {error ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{error}</p>
      ) : null}

      <Button type="submit" size="lg" className="w-full" disabled={pending}>
        {pending ? <Loader2 className="size-4 animate-spin" /> : <CreditCard className="size-4" />}
        {pending ? "جاري تجهيز الدفع..." : "ادفع بالبطاقة وأكمل الطلب"}
      </Button>
      <p className="text-center text-xs text-muted-foreground">الدفع الآمن عبر بوابة مدى / Visa / Mastercard</p>
    </form>
  );
}
