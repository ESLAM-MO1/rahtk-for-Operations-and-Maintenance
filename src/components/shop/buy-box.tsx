"use client";

import * as React from "react";
import { Minus, Plus } from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { useCart } from "@/lib/cart";
import { formatSar } from "@/lib/money";
import { SCENT_LABELS, SIZE_LABELS, type Scent, type Size } from "@/lib/options";

export type BuyVariant = {
  id: string;
  size: string;
  scent: string | null;
  retailPrice: number;
  stock: number;
};

type BuyBoxProps = {
  productSlug: string;
  productName: string;
  imageUrl?: string | null;
  variants: BuyVariant[];
  whatsappNumber: string;
};

function labelSize(size: string) {
  return SIZE_LABELS[size as Size] ?? size;
}

function labelScent(scent: string | null) {
  if (!scent) return "بدون رائحة";
  return SCENT_LABELS[scent as Scent] ?? scent;
}

export function BuyBox({ productSlug, productName, imageUrl, variants, whatsappNumber }: BuyBoxProps) {
  const { add } = useCart();
  const [size, setSize] = React.useState(variants[0]?.size ?? "");
  const sizes = React.useMemo(() => [...new Set(variants.map((variant) => variant.size))], [variants]);
  const scents = React.useMemo(
    () => [...new Set(variants.filter((variant) => variant.size === size).map((variant) => variant.scent ?? ""))],
    [variants, size],
  );
  const [scent, setScent] = React.useState(() => variants[0]?.scent ?? "");
  const [qty, setQty] = React.useState(1);

  React.useEffect(() => {
    const first = variants.find((variant) => variant.size === size && (variant.scent ?? "") === scent);
    if (!first) setScent(variants.find((variant) => variant.size === size)?.scent ?? "");
  }, [size, scent, variants]);

  const variant =
    variants.find((item) => item.size === size && (item.scent ?? "") === scent) ??
    variants.find((item) => item.size === size) ??
    variants[0];

  if (!variant) return null;

  const inStock = variant.stock > 0;
  const maxQty = Math.min(variant.stock, 20);

  function handleAdd() {
    if (!inStock) return;
    add({
      variantId: variant.id,
      productSlug,
      nameAr: productName,
      size: labelSize(variant.size),
      scent: variant.scent ? labelScent(variant.scent) : null,
      unitPrice: variant.retailPrice,
      qty,
      image: imageUrl ?? null,
    });
    toast.success("تمت إضافة المنتج للسلة", { description: `${productName} — ${labelSize(variant.size)}` });
  }

  const whatsappText = encodeURIComponent(`مرحباً، أرغب بطلب ${productName} (${labelSize(variant.size)}) بكمية ${qty}.`);
  const whatsappHref = `https://wa.me/${whatsappNumber}?text=${whatsappText}`;

  return (
    <div className="space-y-6">
      <div className="flex items-baseline gap-2">
        <span className="text-2xl tabular-nums">{formatSar(variant.retailPrice)}</span>
        <span className="text-xs text-muted-foreground">شامل الضريبة</span>
      </div>

      {sizes.length > 1 ? (
        <div className="space-y-2">
          <p className="text-sm">الحجم</p>
          <div className="flex flex-wrap gap-2">
            {sizes.map((item) => (
              <button
                key={item}
                type="button"
                onClick={() => setSize(item)}
                className={`border px-3.5 py-2 text-sm transition-colors ${
                  item === size ? "border-foreground bg-foreground text-background" : "border-border bg-background hover:border-foreground"
                }`}
              >
                {labelSize(item)}
              </button>
            ))}
          </div>
        </div>
      ) : null}

      {scents.length > 1 ? (
        <div className="space-y-2">
          <p className="text-sm">الرائحة</p>
          <div className="flex flex-wrap gap-2">
            {scents.map((item) => (
              <button
                key={item}
                type="button"
                onClick={() => setScent(item)}
                className={`border px-3.5 py-2 text-sm transition-colors ${
                  item === scent ? "border-foreground bg-foreground text-background" : "border-border bg-background hover:border-foreground"
                }`}
              >
                {labelScent(item || null)}
              </button>
            ))}
          </div>
        </div>
      ) : null}

      <div className="space-y-2">
        <p className="text-sm">الكمية</p>
        <div className="flex items-center gap-4">
          <div className="flex items-center border">
            <button
              type="button"
              aria-label="تقليل الكمية"
              className="grid size-10 place-items-center text-muted-foreground hover:text-foreground disabled:opacity-40"
              onClick={() => setQty((value) => Math.max(1, value - 1))}
              disabled={qty <= 1}
            >
              <Minus className="size-4" />
            </button>
            <span className="w-10 text-center text-sm tabular-nums">{qty}</span>
            <button
              type="button"
              aria-label="زيادة الكمية"
              className="grid size-10 place-items-center text-muted-foreground hover:text-foreground disabled:opacity-40"
              onClick={() => setQty((value) => Math.min(maxQty, value + 1))}
              disabled={qty >= maxQty}
            >
              <Plus className="size-4" />
            </button>
          </div>
          <span className={`text-xs ${inStock ? "text-muted-foreground" : "text-destructive"}`}>
            {inStock ? `متوفر (${variant.stock} قطعة)` : "غير متوفر حالياً"}
          </span>
        </div>
      </div>

      <div className="flex flex-col gap-2 sm:flex-row">
        <Button size="lg" className="flex-1" onClick={handleAdd} disabled={!inStock || qty > maxQty}>
          أضف للسلة
        </Button>
        <Button size="lg" variant="outline" className="flex-1" render={<a href={whatsappHref} />}>
          اطلب واتساب
        </Button>
      </div>
    </div>
  );
}
