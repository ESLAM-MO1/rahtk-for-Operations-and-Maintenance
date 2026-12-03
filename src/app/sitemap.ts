import type { MetadataRoute } from "next";
import { site } from "@/lib/env";
import { listCategories, listProducts } from "@/modules/catalog/queries";
import { listPackages } from "@/modules/content/queries";

export const dynamic = "force-dynamic";

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const [categories, products, packages] = await Promise.all([listCategories(), listProducts({}), listPackages()]);

  const staticRoutes = ["", "/shop", "/packages", "/services", "/wholesale", "/quote", "/about", "/quality", "/faq", "/contact"];

  return [
    ...staticRoutes.map((route) => ({ url: `${site.url}${route}`, changeFrequency: "weekly" as const, priority: route === "" ? 1 : 0.7 })),
    ...categories.map((category) => ({ url: `${site.url}/shop/${category.slug}`, changeFrequency: "weekly" as const, priority: 0.8 })),
    ...products.map((product) => ({ url: `${site.url}/shop/p/${product.slug}`, changeFrequency: "weekly" as const, priority: 0.6 })),
    ...packages.map((item) => ({ url: `${site.url}/packages/${item.slug}`, changeFrequency: "monthly" as const, priority: 0.6 })),
  ];
}
