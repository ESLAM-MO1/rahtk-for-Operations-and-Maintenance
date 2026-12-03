import "server-only";
import { db } from "@/lib/db";

const productInclude = {
  subcategory: { include: { category: true } },
  variants: { orderBy: { retailPrice: "asc" } as const },
  images: { orderBy: { position: "asc" } as const },
} as const;

export async function listCategories() {
  return db.category.findMany({
    where: { isVisible: true },
    orderBy: { position: "asc" },
    include: { _count: { select: { subcategories: { where: { products: { some: { isActive: true } } } } } } },
  });
}

export async function listBestSellers(limit = 8) {
  return db.product.findMany({
    where: { isActive: true, wholesaleOnly: false },
    orderBy: [{ position: "asc" }, { createdAt: "desc" }],
    take: limit,
    include: productInclude,
  });
}

export async function listProducts(options: { categorySlug?: string; subcategorySlug?: string; q?: string; limit?: number } = {}) {
  const { categorySlug, subcategorySlug, q, limit } = options;
  return db.product.findMany({
    where: {
      isActive: true,
      ...(categorySlug ? { subcategory: { category: { slug: categorySlug } } } : {}),
      ...(subcategorySlug ? { subcategory: { slug: subcategorySlug } } : {}),
      ...(q ? { OR: [{ nameAr: { contains: q, mode: "insensitive" as const } }, { shortDesc: { contains: q, mode: "insensitive" as const } }] } : {}),
    },
    orderBy: [{ position: "asc" }, { nameAr: "asc" }],
    take: limit,
    include: productInclude,
  });
}

export async function listWholesaleProducts() {
  return db.product.findMany({
    where: { isActive: true, wholesaleOnly: false },
    orderBy: [{ position: "asc" }, { nameAr: "asc" }],
    include: productInclude,
  });
}

export async function getCategory(slug: string) {
  return db.category.findUnique({
    where: { slug },
    include: {
      subcategories: {
        orderBy: { position: "asc" },
        include: {
          products: {
            where: { isActive: true },
            orderBy: { position: "asc" },
            include: productInclude,
          },
        },
      },
    },
  });
}

export async function getProduct(slug: string) {
  return db.product.findUnique({
    where: { slug },
    include: {
      subcategory: { include: { category: true } },
      variants: { orderBy: { retailPrice: "asc" } },
      images: { orderBy: { position: "asc" } },
      reviews: { where: { status: "approved" }, take: 6, orderBy: { createdAt: "desc" } },
    },
  });
}

export async function listRelatedProducts(productId: string, subcategoryId: string, limit = 4) {
  return db.product.findMany({
    where: { isActive: true, subcategoryId, id: { not: productId } },
    take: limit,
    include: productInclude,
  });
}

export async function getPackage(slug: string) {
  return db.package.findUnique({
    where: { slug },
    include: {
      items: {
        include: {
          product: { include: { subcategory: { include: { category: true } } } },
          variant: true,
        },
      },
    },
  });
}

export type CatalogProduct = Awaited<ReturnType<typeof listProducts>>[number];
