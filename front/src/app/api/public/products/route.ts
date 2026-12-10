import { NextResponse } from "next/server";
import { db } from "@/lib/db";
import { absoluteImageUrl } from "@/lib/media";

export const dynamic = "force-dynamic";

const headers = { "Access-Control-Allow-Origin": "*", "Cache-Control": "no-store" };

export async function GET(request: Request) {
  const url = new URL(request.url);
  const q = url.searchParams.get("q")?.trim() ?? "";
  const category = url.searchParams.get("category")?.trim() ?? "";

  const products = await db.product.findMany({
    where: {
      isActive: true,
      ...(category ? { subcategory: { category: { slug: category } } } : {}),
      ...(q
        ? {
            OR: [
              { nameAr: { contains: q, mode: "insensitive" as const } },
              { shortDesc: { contains: q, mode: "insensitive" as const } },
            ],
          }
        : {}),
    },
    orderBy: [{ position: "asc" }, { nameAr: "asc" }],
    take: 60,
    select: {
      id: true,
      slug: true,
      nameAr: true,
      shortDesc: true,
      description: true,
      subcategory: { select: { nameAr: true, category: { select: { nameAr: true, slug: true } } } },
      variants: {
        orderBy: { retailPrice: "asc" },
        select: { id: true, size: true, scent: true, retailPrice: true, wholesalePrice: true, stock: true },
      },
      images: { orderBy: { position: "asc" }, select: { url: true } },
    },
  });

  return NextResponse.json(
    {
      products: products.map((item) => ({
        id: item.id,
        slug: item.slug,
        nameAr: item.nameAr,
        description: item.shortDesc ?? item.description ?? "",
        category: item.subcategory.category.nameAr,
        categorySlug: item.subcategory.category.slug,
        imageUrl: item.images[0] ? absoluteImageUrl(item.images[0].url) : "/brand/pkg-home.webp",
        variants: item.variants.map((variant) => ({
          id: variant.id,
          size: variant.size,
          scent: variant.scent,
          retailPrice: variant.retailPrice,
          wholesalePrice: variant.wholesalePrice,
          stock: variant.stock,
        })),
      })),
    },
    { headers },
  );
}
