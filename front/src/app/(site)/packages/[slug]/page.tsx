import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronLeft, PackageOpen } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Price } from "@/components/shop/price";
import { PackageCard } from "@/components/shop/package-card";
import { PackageOrderForm } from "@/components/shop/package-order-form";
import { SubscribeButton } from "@/components/account/subscription-actions";
import { ProductGrid } from "@/components/shop/product-grid";
import { SectionHeading } from "@/components/shop/section-heading";
import { getPackage } from "@/modules/catalog/queries";
import { listPackages, getContactInfo } from "@/modules/content/queries";
import { arabicCount } from "@/lib/arabic";
import { formatSar } from "@/lib/money";
import { getSessionUser } from "@/lib/session";
import { PLACE_LABELS, SCENT_LABELS, SIZE_LABELS, type Scent, type Size } from "@/lib/options";

export const dynamic = "force-dynamic";

type PlaceKey = keyof typeof PLACE_LABELS;

export async function generateMetadata({ params }: { params: Promise<{ slug: string }> }): Promise<Metadata> {
  const { slug } = await params;
  const item = await getPackage(slug);
  if (!item) return { title: "الباقة غير موجودة" };
  return { title: item.nameAr, description: item.description ?? undefined };
}

export default async function PackagePage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const [item, packages, user, contact] = await Promise.all([getPackage(slug), listPackages(), getSessionUser(), getContactInfo()]);
  if (!item || !item.isActive) notFound();

  const text = encodeURIComponent(`مرحباً، أرغب بطلب ${item.nameAr} بسعر ${formatSar(item.price)}.`);
  const others = packages.filter((row) => row.id !== item.id).slice(0, 3);

  return (
    <div className="mx-auto max-w-7xl space-y-16 px-4 py-10">
      <nav className="flex items-center gap-1 text-xs text-muted-foreground">
        <Link href="/" className="hover:underline">الرئيسية</Link>
        <ChevronLeft className="size-3.5" />
        <Link href="/packages" className="hover:underline">الباقات</Link>
        <ChevronLeft className="size-3.5" />
        <span className="text-foreground">{item.nameAr}</span>
      </nav>

      <div className="grid gap-10 lg:grid-cols-2">
        <div className="flex flex-col justify-between gap-6 rounded-2xl border border-border bg-gradient-to-br from-secondary to-accent p-8 sm:p-10">
          <div className="flex items-baseline justify-between gap-3 border-b border-border pb-4">
            <p className="text-xs font-semibold uppercase tracking-[0.18em] text-primary/70">محتويات الباقة</p>
            <p className="text-xs text-muted-foreground">
              {arabicCount(item.items.length, "منتج واحد", "منتجان", "منتجات")}
            </p>
          </div>
          <ul className="-space-y-px">
            {item.items.slice(0, 5).map((row) => (
              <li key={row.id} className="flex items-center justify-between gap-4 border-t border-border py-2.5 text-sm first:border-t-0">
                <span className="line-clamp-1">{row.product.nameAr}</span>
                <span className="shrink-0 tabular-nums text-muted-foreground">× {row.qty}</span>
              </li>
            ))}
          </ul>
          {item.items.length > 5 ? (
            <p className="text-xs text-muted-foreground">
              و{arabicCount(item.items.length - 5, "منتج آخر", "منتجان آخران", "منتجات أخرى")} في التفاصيل بالأسفل
            </p>
          ) : null}
        </div>

        <div className="space-y-6">
          <div className="space-y-2">
            <p className="text-xs font-semibold text-muted-foreground">{PLACE_LABELS[item.audience as PlaceKey] ?? item.audience}</p>
            <h1 className="text-3xl font-bold leading-snug sm:text-4xl">{item.nameAr}</h1>
            <p className="text-base leading-8 text-muted-foreground">{item.description}</p>
          </div>

          <Price price={item.price} comparePrice={item.comparePrice} size="lg" />
          {item.subscriptionPrice ? (
            <p className="text-sm text-muted-foreground">
              اشتراك شهري: <span className="font-semibold tabular-nums text-foreground">{formatSar(item.subscriptionPrice)}</span>
            </p>
          ) : null}

          <div className="flex flex-col gap-3 sm:flex-row">
            <Button size="lg" variant="outline" className="flex-1" render={<a href={`https://wa.me/${contact.whatsapp}?text=${text}`} />}>
              اطلب الباقة واتساب
            </Button>
            <Button size="lg" variant="outline" className="flex-1" render={<Link href="/quote" />}>
              عرض سعر مؤسسي
            </Button>
          </div>

          <PackageOrderForm
            packageId={item.id}
            packageName={item.nameAr}
            price={item.price}
            defaults={{ name: user?.name ?? "", phone: user?.phone ?? "", email: user?.email ?? "" }}
          />
          {item.subscriptionPrice ? (
            user ? (
              <SubscribeButton packageId={item.id} label={`اشترك شهرياً بـ ${(item.subscriptionPrice / 100).toFixed(0)} ر.س`} />
            ) : (
              <p className="text-sm text-muted-foreground">
                <Link href="/account" className="font-semibold text-primary underline underline-offset-4 hover:text-primary/80">سجل دخولك</Link>{" "}
                لتفعيل الاشتراك الشهري بسعر أوفر.
              </p>
            )
          ) : null}

          <ul className="space-y-2 border-t pt-4 text-xs text-muted-foreground">
            <li className="flex items-center gap-2"><span className="inline-block size-1.5 rounded-full bg-primary" />توصيل مجاني فوق 300 ر.س</li>
            <li className="flex items-center gap-2"><span className="inline-block size-1.5 rounded-full bg-primary" />إمكانية الاشتراك الشهري بسعر أوفر</li>
            <li className="flex items-center gap-2"><span className="inline-block size-1.5 rounded-full bg-primary" />فاتورة ضريبية معتمدة</li>
          </ul>
        </div>
      </div>

      <section className="rounded-2xl border border-border bg-card p-6 shadow-sm sm:p-8">
        <SectionHeading title="محتويات الباقة" />
        <ul className="max-w-3xl">
          {item.items.map((row) => (
            <li key={row.id} className="flex items-center justify-between gap-4 border-b border-border py-3 text-sm last:border-0">
              <span>
                {row.product.nameAr}
                <span className="ms-2 text-xs text-muted-foreground">
                  {row.variant
                    ? `${SIZE_LABELS[row.variant.size as Size] ?? row.variant.size}${
                        row.variant.scent ? ` / ${SCENT_LABELS[row.variant.scent as Scent] ?? row.variant.scent}` : ""
                      }`
                    : row.product.subcategory.nameAr}
                </span>
              </span>
              <span className="shrink-0 tabular-nums text-muted-foreground">× {row.qty}</span>
            </li>
          ))}
        </ul>
      </section>

      {others.length > 0 ? (
        <section className="border-t pt-10">
          <SectionHeading title="باقات أخرى" action={{ label: "كل الباقات", href: "/packages" }} />
          <div className="grid gap-5 sm:grid-cols-3">
            {others.map((row) => (
              <PackageCard
                key={row.id}
                item={{
                  slug: row.slug,
                  nameAr: row.nameAr,
                  description: row.description,
                  audience: row.audience,
                  price: row.price,
                  comparePrice: row.comparePrice,
                  subscriptionPrice: row.subscriptionPrice,
                  items: row.items.map((entry) => ({ productName: entry.product.nameAr, qty: entry.qty })),
                }}
              />
            ))}
          </div>
        </section>
      ) : null}
    </div>
  );
}
