"use client";

import Link from "next/link";
import { Minus, Plus, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { useCart } from "@/lib/cart";
import { formatSar } from "@/lib/money";

export function CartView({ shippingFlat, freeThreshold }: { shippingFlat: number; freeThreshold: number }) {
  const { lines, ready, subtotal, setQty, remove } = useCart();

  if (!ready) {
    return <div className="h-40 bg-secondary/50" />;
  }

  if (lines.length === 0) {
    return (
      <div className="py-16 text-center">
        <p className="font-medium">سلتك فاضية</p>
        <p className="mt-1 text-sm text-muted-foreground">ابدأ من أقسام المتجر أو جرّب باقة جاهزة.</p>
        <div className="mt-6 flex justify-center gap-3">
          <Button render={<Link href="/shop" />}>تصفح المتجر</Button>
          <Button variant="outline" render={<Link href="/packages" />}>الباقات</Button>
        </div>
      </div>
    );
  }

  const shipping = subtotal >= freeThreshold ? 0 : shippingFlat;
  const total = subtotal + shipping;

  return (
    <div className="grid gap-12 lg:grid-cols-[1.5fr_1fr]">
      {/* Dawn: cart rows with top border, no card boxes */}
      <div className="border-t">
        {lines.map((line) => (
          <div key={line.variantId} className="flex gap-4 border-b py-5">
            <Link href={`/shop/p/${line.productSlug}`} className="size-20 shrink-0 overflow-hidden border bg-gold/10">
              {line.image ? (
                /* eslint-disable-next-line @next/next/no-img-element */
                <img src={line.image} alt={line.nameAr} className="size-full object-cover" />
              ) : null}
            </Link>
            <div className="flex-1 space-y-1">
              <Link href={`/shop/p/${line.productSlug}`} className="text-sm hover:underline underline-offset-4">
                {line.nameAr}
              </Link>
              <p className="text-xs text-muted-foreground">
                {line.size}
                {line.scent ? ` / ${line.scent}` : ""}
              </p>
              <p className="text-sm tabular-nums">{formatSar(line.unitPrice)}</p>
            </div>
            <div className="flex flex-col items-end justify-between gap-2">
              <button
                type="button"
                aria-label="حذف"
                onClick={() => remove(line.variantId)}
                className="text-xs text-muted-foreground underline underline-offset-4 hover:text-foreground"
              >
                إزالة
              </button>
              <div className="flex items-center border">
                <button
                  type="button"
                  aria-label="تقليل"
                  className="grid size-8 place-items-center text-muted-foreground hover:text-foreground"
                  onClick={() => setQty(line.variantId, line.qty - 1)}
                >
                  <Minus className="size-3.5" />
                </button>
                <span className="w-8 text-center text-sm tabular-nums">{line.qty}</span>
                <button
                  type="button"
                  aria-label="زيادة"
                  className="grid size-8 place-items-center text-muted-foreground hover:text-foreground"
                  onClick={() => setQty(line.variantId, line.qty + 1)}
                >
                  <Plus className="size-3.5" />
                </button>
              </div>
              <p className="text-sm tabular-nums">{formatSar(line.unitPrice * line.qty)}</p>
            </div>
          </div>
        ))}
      </div>

      {/* Dawn: checkout summary, plain with separators */}
      <aside className="h-fit lg:sticky lg:top-40">
        <h2 className="border-b pb-3 font-medium">ملخص الطلب</h2>
        <dl className="space-y-3 pt-4 text-sm">
          <div className="flex justify-between">
            <dt className="text-muted-foreground">المجموع</dt>
            <dd className="tabular-nums">{formatSar(subtotal)}</dd>
          </div>
          <div className="flex justify-between">
            <dt className="text-muted-foreground">التوصيل</dt>
            <dd className="tabular-nums">{shipping === 0 ? "مجاني" : formatSar(shipping)}</dd>
          </div>
          {shipping > 0 ? (
            <p className="text-xs text-muted-foreground">
              أضف {formatSar(freeThreshold - subtotal)} للحصول على توصيل مجاني.
            </p>
          ) : null}
          <div className="flex justify-between border-t pt-3 text-base font-medium">
            <dt>الإجمالي</dt>
            <dd className="tabular-nums">{formatSar(total)}</dd>
          </div>
          <p className="text-xs text-muted-foreground">شامل ضريبة القيمة المضافة.</p>
        </dl>
        <Button size="lg" className="mt-6 w-full" render={<Link href="/checkout" />}>
          إتمام الطلب
        </Button>
        <Button variant="outline" className="mt-2 w-full" render={<Link href="/shop" />}>
          متابعة التسوق
        </Button>
      </aside>
    </div>
  );
}
