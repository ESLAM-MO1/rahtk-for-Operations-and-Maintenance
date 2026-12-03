import { ProductCard } from "@/components/shop/product-card";

export type GridProduct = {
  id: string;
  slug: string;
  nameAr: string;
  wholesaleOnly: boolean;
  subcategory: { category: { nameAr: string; slug: string } };
  images: { url: string }[];
  variants: { retailPrice: number; wholesalePrice: number | null }[];
};

export function ProductGrid({ products }: { products: GridProduct[] }) {
  if (products.length === 0) {
    return (
      <div className="rounded-xl border border-dashed p-10 text-center text-sm text-muted-foreground">
        لا توجد منتجات مطابقة حالياً.
      </div>
    );
  }

  return (
    <div className="grid grid-cols-2 gap-4 md:grid-cols-3 lg:grid-cols-4">
      {products.map((product) => (
        <ProductCard
          key={product.id}
          product={{
            slug: product.slug,
            nameAr: product.nameAr,
            categoryName: product.subcategory.category.nameAr,
            categorySlug: product.subcategory.category.slug,
            wholesaleOnly: product.wholesaleOnly,
            wholesalePrice: product.variants.find((variant) => variant.wholesalePrice)?.wholesalePrice ?? null,
            image: product.images[0]?.url ?? null,
            variants: product.variants.map((variant) => ({ retailPrice: variant.retailPrice })),
          }}
        />
      ))}
    </div>
  );
}
