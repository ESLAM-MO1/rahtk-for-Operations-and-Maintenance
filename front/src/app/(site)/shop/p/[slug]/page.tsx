import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronLeft, Star, PackageOpen } from "lucide-react";
import { BuyBox } from "@/components/shop/buy-box";
import { ProductGrid } from "@/components/shop/product-grid";
import { ReviewForm } from "@/components/shop/review-form";
import { SectionHeading } from "@/components/shop/section-heading";
import { getProduct, listRelatedProducts } from "@/modules/catalog/queries";
import { getContactInfo } from "@/modules/content/queries";
import { getSessionUser } from "@/lib/session";
import { SCENT_LABELS, SIZE_LABELS, type Scent, type Size } from "@/lib/options";

export const dynamic = "force-dynamic";

export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const { slug } = await params;
  const product = await getProduct(slug);
  if (!product) return { title: "المنتج غير موجود" };
  return {
    title: product.seoTitle ?? product.nameAr,
    description: product.seoDescription ?? product.shortDesc ?? undefined,
  };
}

export default async function ProductPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const product = await getProduct(slug);
  if (!product || !product.isActive) notFound();

  const user = await getSessionUser();
  const related = await listRelatedProducts(product.id, product.subcategoryId, 4);
  const contact = await getContactInfo();
  const rating = product.reviews.length
    ? product.reviews.reduce((sum, review) => sum + review.rating, 0) / product.reviews.length
    : 0;
  const wholesaleRows = product.variants.filter((variant) => variant.wholesalePrice);

  return (
    <div className="mx-auto max-w-7xl space-y-16 px-4 py-10">
      <nav className="flex flex-wrap items-center gap-1 text-xs text-muted-foreground">
        <Link href="/" className="hover:underline">الرئيسية</Link>
        <ChevronLeft className="size-3.5" />
        <Link href="/shop" className="hover:underline">المتجر</Link>
        <ChevronLeft className="size-3.5" />
        <Link href={`/shop/${product.subcategory.category.slug}`} className="hover:underline">
          {product.subcategory.category.nameAr}
        </Link>
        <ChevronLeft className="size-3.5" />
        <span className="text-foreground">{product.nameAr}</span>
      </nav>

      <div className="grid gap-10 lg:grid-cols-2">
        <div className="space-y-3">
          {product.images.length > 0 ? (
            product.images.map((image, index) => (
              <div key={image.id} className="aspect-square overflow-hidden rounded-2xl border border-border bg-secondary">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={image.url} alt={image.alt ?? `${product.nameAr} - ${index + 1}`} className="size-full object-cover" />
              </div>
            ))
          ) : (
            <div className="flex aspect-square flex-col items-center justify-center gap-4 rounded-2xl border border-border bg-gradient-to-br from-secondary to-accent text-primary/30">
              <PackageOpen className="size-20" strokeWidth={1} />
              <p className="text-sm font-medium text-muted-foreground">صورة المنتج قريباً</p>
            </div>
          )}
        </div>

        <div className="space-y-6">
          <div className="space-y-2">
            <p className="text-xs font-semibold text-muted-foreground">
              {product.subcategory.category.nameAr} / {product.subcategory.nameAr}
            </p>
            <h1 className="text-3xl font-bold leading-snug sm:text-4xl">{product.nameAr}</h1>
            <div className="flex items-center gap-2 text-xs text-muted-foreground">
              <span className="flex items-center gap-0.5 text-gold">
                {[1, 2, 3, 4, 5].map((item) => (
                  <Star key={item} className="size-3.5" fill={item <= Math.round(rating) ? "currentColor" : "none"} />
                ))}
              </span>
              {rating ? `${rating.toFixed(1)} من 5` : "لا توجد تقييمات بعد"}
            </div>
            {product.shortDesc ? <p className="text-base leading-8 text-muted-foreground">{product.shortDesc}</p> : null}
          </div>

          <BuyBox
            productSlug={product.slug}
            productName={product.nameAr}
            imageUrl={product.images[0]?.url ?? null}
            whatsappNumber={contact.whatsapp}
            variants={product.variants.map((variant) => ({
              id: variant.id,
              size: variant.size,
              scent: variant.scent,
              retailPrice: variant.retailPrice,
              stock: variant.stock,
            }))}
          />

          <ul className="space-y-2 border-t pt-4 text-xs text-muted-foreground">
            <li className="flex items-center gap-2"><span className="inline-block size-1.5 rounded-full bg-primary" />توصيل 1-2 يوم داخل الرياض، وشحن لكل مناطق المملكة</li>
            <li className="flex items-center gap-2"><span className="inline-block size-1.5 rounded-full bg-primary" />ضمان استرجاع 7 أيام</li>
            <li className="flex items-center gap-2"><span className="inline-block size-1.5 rounded-full bg-primary" />تصنيع سعودي مرخص من مصنع راحتك</li>
          </ul>
        </div>
      </div>

      {product.description || product.usage || product.ingredients ? (
        <section className="grid gap-6 rounded-2xl border border-border bg-card p-6 shadow-sm sm:grid-cols-[180px_1fr] sm:p-8">
          {[
            { title: "الوصف", body: product.description ?? "منتج من تصنيع راحتك للمنظفات." },
            { title: "طريقة الاستخدام", body: product.usage ?? "اتبع التعليمات الموجودة على العبوة." },
            { title: "المكونات", body: product.ingredients ?? "مكونات آمنة ومطابقة للمواصفات السعودية." },
          ].map((block) => (
            <div key={block.title} className="contents">
              <h2 className="text-base font-bold sm:pt-1">{block.title}</h2>
              <p className="max-w-3xl text-sm leading-7 text-muted-foreground">{block.body}</p>
            </div>
          ))}
        </section>
      ) : null}

      {wholesaleRows.length > 0 ? (
        <section className="rounded-2xl border border-border bg-card p-6 shadow-sm sm:p-8">
          <SectionHeading title="أسعار الجملة" subtitle="الحد الأدنى 10 كراتين، وتُعتمد أسعار الشركات بعد التسجيل" />
          <div className="overflow-x-auto">
            <table className="w-full max-w-3xl border-collapse text-sm">
              <thead>
                <tr className="border-b">
                  <th className="px-3 py-3 text-start font-bold">الحجم</th>
                  <th className="px-3 py-3 text-start font-bold">الرائحة</th>
                  <th className="px-3 py-3 text-start font-bold">سعر المفرد</th>
                  <th className="px-3 py-3 text-start font-bold">سعر الجملة</th>
                </tr>
              </thead>
              <tbody>
                {wholesaleRows.map((variant) => (
                  <tr key={variant.id} className="border-b last:border-0">
                    <td className="px-3 py-3">{SIZE_LABELS[variant.size as Size] ?? variant.size}</td>
                    <td className="px-3 py-3 text-muted-foreground">
                      {variant.scent ? SCENT_LABELS[variant.scent as Scent] ?? variant.scent : "بدون رائحة"}
                    </td>
                    <td className="px-3 py-3 tabular-nums">{(variant.retailPrice / 100).toFixed(2)} ر.س</td>
                    <td className="px-3 py-3 tabular-nums font-semibold text-primary">
                      {variant.wholesalePrice ? `${(variant.wholesalePrice / 100).toFixed(2)} ر.س` : "—"}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      ) : null}

      {product.reviews.length > 0 ? (
        <section className="border-t pt-10">
          <SectionHeading title="تقييمات العملاء" subtitle={`${product.reviews.length} تقييم معتمد`} />
          <div className="grid gap-4 md:grid-cols-3">
            {product.reviews.map((review) => (
              <div key={review.id} className="rounded-xl border border-border bg-card p-5 shadow-sm">
                <div className="flex items-center gap-0.5 text-gold">
                  {[1, 2, 3, 4, 5].map((item) => (
                    <Star key={item} className="size-3.5" fill={item <= review.rating ? "currentColor" : "none"} />
                  ))}
                </div>
                <p className="mt-3 text-sm leading-7 text-muted-foreground">{review.text ?? "تقييم بدون تعليق."}</p>
                <p className="mt-3 text-xs font-bold">{review.name}</p>
              </div>
            ))}
          </div>
        </section>
      ) : null}

      <section className="border-t pt-10">
        <SectionHeading title="أضف تقييمك" />
        <div className="max-w-xl rounded-xl border border-border bg-card p-6 shadow-sm">
          {user ? (
            <ReviewForm productId={product.id} productSlug={product.slug} defaultName={user.name} />
          ) : (
            <p className="text-sm text-muted-foreground">
              <Link href="/account" className="font-semibold text-primary underline underline-offset-4 hover:text-primary/80">سجل دخولك</Link>{" "}
              لإضافة تقييم على هذا المنتج.
            </p>
          )}
        </div>
      </section>

      {related.length > 0 ? (
        <section className="border-t pt-10">
          <SectionHeading title="منتجات مشابهة" action={{ label: "كل القسم", href: `/shop/${product.subcategory.category.slug}` }} />
          <ProductGrid products={related} />
        </section>
      ) : null}
    </div>
  );
}
