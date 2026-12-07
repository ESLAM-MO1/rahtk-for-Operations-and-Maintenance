import Link from "next/link";
import { ArrowLeft, Check, PackageOpen } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Price } from "@/components/shop/price";
import { arabicCount } from "@/lib/arabic";
import { formatSar } from "@/lib/money";
import { getPackageArt, isPhoto } from "@/lib/illustrations";
import { PLACE_LABELS, type PlaceType } from "@/lib/options";
import { cn } from "@/lib/utils";

export type PackageCardData = {
  slug: string;
  nameAr: string;
  description: string | null;
  audience: string;
  price: number;
  comparePrice: number | null;
  subscriptionPrice: number | null;
  image?: string | null;
  items: { productName: string; qty: number }[];
};

export function PackageCard({ item }: { item: PackageCardData }) {
  const placeLabel = PLACE_LABELS[item.audience as PlaceType] ?? item.audience;
  const extra = item.items.length > 4 ? item.items.slice(4) : [];
  const restPreview = extra.map((entry) => entry.productName).join("، ");
  const countLabel = arabicCount(item.items.length, "منتج واحد", "منتجان", "منتجات");
  const art = getPackageArt(item.audience, item.image);
  const hasPhoto = isPhoto(art);

  return (
    <article className="group flex flex-col overflow-hidden rounded-xl border border-border bg-card shadow-sm transition-all hover:-translate-y-0.5 hover:border-primary/40 hover:shadow-md">
      <div className="flex items-center justify-between gap-3 bg-secondary px-5 py-2.5">
        <span className="text-[11px] font-semibold tracking-wide text-primary">{placeLabel}</span>
        <span className="text-[11px] text-muted-foreground">{countLabel}</span>
      </div>

      <div className="relative aspect-[16/10] overflow-hidden bg-gradient-to-br from-secondary to-accent">
        {hasPhoto ? (
          /* eslint-disable-next-line @next/next/no-img-element */
          <img src={art!} alt={item.nameAr} width={800} height={600} loading="eager" className="size-full object-cover transition-transform duration-500 group-hover:scale-105" />
        ) : (
          <div className="flex h-full flex-col items-center justify-center gap-2 text-primary/40">
            <PackageOpen className="size-12" strokeWidth={1.2} />
            <span className="text-[10px] font-semibold uppercase tracking-widest text-muted-foreground">باقة راحتك</span>
          </div>
        )}
      </div>

      <div className="flex flex-1 flex-col p-5">
        <Link href={`/packages/${item.slug}`} className="line-clamp-1 text-lg font-bold text-primary underline-offset-4 hover:underline">
          {item.nameAr}
        </Link>

        {item.description ? (
          <p className="mt-2 line-clamp-2 text-sm leading-7 text-muted-foreground">{item.description}</p>
        ) : null}

        {item.items.length > 0 ? (
          <ul className="mt-4 space-y-1.5 text-xs text-muted-foreground">
            {item.items.slice(0, 4).map((entry, index) => (
              <li key={index} className="flex items-start gap-2">
                <Check className="mt-0.5 size-3.5 shrink-0 text-primary" strokeWidth={2.5} />
                <span className="flex-1 truncate">{entry.productName}</span>
                <span className="shrink-0 tabular-nums">×{entry.qty}</span>
              </li>
            ))}
            {item.items.length > 4 ? (
              <li className="ps-5 text-foreground/70" title={restPreview}>
                و{arabicCount(item.items.length - 4, "منتج آخر", "منتجان آخران", "منتجات أخرى")}
              </li>
            ) : null}
          </ul>
        ) : (
          <p className="mt-4 text-xs text-muted-foreground">لم تُضف عناصر لهذه الباقة بعد.</p>
        )}

        <div className="mt-auto pt-5">
          <Price price={item.price} comparePrice={item.comparePrice} size="lg" />
          {item.subscriptionPrice ? (
            <p className="mt-1 text-xs text-muted-foreground">
              أو اشترك شهرياً بـ <span className="font-semibold tabular-nums text-foreground">{formatSar(item.subscriptionPrice)}</span>
            </p>
          ) : null}

          <Button className="mt-4 w-full" render={<Link href={`/packages/${item.slug}`} />}>
            تفاصيل الباقة
            <ArrowLeft className="size-4" />
          </Button>
        </div>
      </div>
    </article>
  );
}
