import Link from "next/link";
import { ArrowUpRight, ImageIcon } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Price } from "@/components/shop/price";
import { isPhoto } from "@/lib/illustrations";
import { cn } from "@/lib/utils";

export type ProductCardData = {
  slug: string;
  nameAr: string;
  categoryName: string;
  categorySlug?: string;
  wholesaleOnly: boolean;
  wholesalePrice: number | null;
  image?: string | null;
  variants: { retailPrice: number }[];
};

const categoryEmoji: Record<string, string> = {
  "personal-care": "🧴",
  disinfectants: "🧼",
  laundry: "👕",
  "home-cleaning": "🏠",
  "insect-control": "🦟",
  institutional: "🏢",
  "car-care": "🚗",
  industrial: "⚙️",
};

export function ProductCard({ product }: { product: ProductCardData }) {
  const cheapest = product.variants.reduce(
    (min, variant) => (variant.retailPrice < min ? variant.retailPrice : min),
    product.variants[0]?.retailPrice ?? 0,
  );

  const hasPhoto = isPhoto(product.image);
  const emoji = categoryEmoji[product.categorySlug ?? ""] ?? "✨";

  return (
    <article className="group flex flex-col overflow-hidden rounded-xl border border-border bg-card shadow-sm transition-all hover:-translate-y-0.5 hover:shadow-md">
      <Link
        href={`/shop/p/${product.slug}`}
        className="relative block aspect-square overflow-hidden bg-secondary"
      >
        {hasPhoto ? (
          /* eslint-disable-next-line @next/next/no-img-element */
          <img
            src={product.image!}
            alt={product.nameAr}
            loading="eager"
            className="size-full object-cover transition-transform duration-500 group-hover:scale-105"
          />
        ) : (
          <div className="flex h-full flex-col items-center justify-center gap-3 bg-gradient-to-br from-secondary to-accent text-4xl">
            <span aria-hidden>{emoji}</span>
            <span className="text-[10px] font-semibold uppercase tracking-widest text-muted-foreground">راحتك</span>
          </div>
        )}
        {product.wholesaleOnly ? (
          <span className="absolute start-3 top-3 rounded-md bg-gold px-2 py-1 text-[11px] font-semibold text-gold-foreground shadow-sm">
            جملة بالكرتون
          </span>
        ) : null}
        <span
          aria-hidden
          className="absolute end-3 top-3 grid size-8 place-items-center rounded-full bg-background/90 text-primary opacity-100 shadow-sm transition-opacity duration-300 sm:opacity-0 sm:group-hover:opacity-100"
        >
          <ArrowUpRight className="size-4" />
        </span>
      </Link>

      <div className="flex flex-1 flex-col gap-1.5 p-4">
        {product.categorySlug ? (
          <Link
            href={`/shop/${product.categorySlug}`}
            className="text-[11px] font-medium tracking-wide text-muted-foreground hover:text-primary"
          >
            {product.categoryName}
          </Link>
        ) : (
          <p className="text-[11px] font-medium tracking-wide text-muted-foreground">{product.categoryName}</p>
        )}

        <h3 className="text-sm font-semibold leading-6">
          <Link href={`/shop/p/${product.slug}`} className="hover:text-primary">
            {product.nameAr}
          </Link>
        </h3>

        <div className="mt-auto pt-2">
          <Price price={cheapest} size="sm" />
          {product.wholesalePrice ? (
            <p className="mt-1 text-xs tabular-nums text-muted-foreground">جملة {product.wholesalePrice / 100} ر.س</p>
          ) : null}
        </div>

        <Button
          size="sm"
          variant="outline"
          className="mt-3 w-full"
          render={<Link href={`/shop/p/${product.slug}`} />}
        >
          عرض التفاصيل
        </Button>
      </div>
    </article>
  );
}
