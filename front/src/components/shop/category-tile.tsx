import Link from "next/link";
import { ArrowLeft } from "lucide-react";

const categoryIcons: Record<string, string> = {
  "personal-care": "🧴",
  disinfectants: "🧼",
  laundry: "👕",
  "home-cleaning": "🏠",
  "insect-control": "🦟",
  institutional: "🏢",
  "car-care": "🚗",
  industrial: "⚙️",
};

type CategoryTileData = {
  slug: string;
  nameAr: string;
  description?: string | null;
  image: string | null;
  count: number;
};

export function CategoryTile({ category }: { category: CategoryTileData }) {
  const monogram = category.nameAr.slice(0, 2);
  return (
    <Link
      href={`/shop/${category.slug}`}
      className="group relative flex flex-col overflow-hidden rounded-xl border border-border bg-card shadow-sm transition-all hover:-translate-y-0.5 hover:border-primary/40 hover:shadow-md"
    >
      <div className="relative aspect-[5/4] overflow-hidden bg-gradient-to-br from-secondary to-accent">
        {category.image ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img src={category.image} alt={category.nameAr} className="absolute inset-0 size-full object-cover" />
        ) : (
          <div className="absolute inset-0 flex flex-col items-center justify-center gap-2">
            <span className="text-4xl" aria-hidden>
              {categoryIcons[category.slug] ?? "✨"}
            </span>
            <span className="rounded-full bg-background/80 px-2.5 py-0.5 text-[10px] font-semibold text-muted-foreground backdrop-blur">
              {monogram}
            </span>
          </div>
        )}
      </div>
      <div className="flex flex-1 items-center justify-between gap-3 border-t border-border px-4 py-3">
        <div className="min-w-0">
          <p className="truncate text-sm font-semibold group-hover:text-primary">{category.nameAr}</p>
          <p className="mt-0.5 text-[11px] text-muted-foreground">{category.count} منتج</p>
        </div>
        <ArrowLeft className="size-4 shrink-0 text-primary transition-transform duration-300 group-hover:-translate-x-1" />
      </div>
    </Link>
  );
}
