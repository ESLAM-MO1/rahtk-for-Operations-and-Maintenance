import Link from "next/link";
import { ArrowLeft, BadgeCheck, Building2, CheckCircle2, MessageCircle, Quote, ShieldCheck, Sparkles, Star, Truck, Wrench } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Hero } from "@/components/site/hero";
import { ProductCard } from "@/components/shop/product-card";
import { PackageCard } from "@/components/shop/package-card";
import { CategoryTile } from "@/components/shop/category-tile";
import { SectionHeading } from "@/components/shop/section-heading";
import { listBestSellers, listCategories } from "@/modules/catalog/queries";
import { listPackages, listSections, listSiteReviews, listTestimonials } from "@/modules/content/queries";
import { SiteReviewForm } from "@/components/site/site-review-form";
import { ReviewsCarousel } from "@/components/site/reviews-carousel";
import { EcosystemStrip } from "@/components/site/ecosystem-strip";
import { getSessionUser } from "@/lib/session";
import { getContactInfo } from "@/modules/content/queries";
import { cn } from "@/lib/utils";

export const dynamic = "force-dynamic";

const stats = [
  { value: "+١٢", label: "سنة في التصنيع والتشغيل" },
  { value: "+٤٠٠", label: "منشأة ومدرسة تخدمها راحتك" },
  { value: "٨", label: "أقسام منتجات وشعبة جملة" },
  { value: "٧ أيام", label: "ضمان استرجاع على كل طلب" },
];

const trustItems = [
  { icon: Sparkles, title: "تصنيع مرخّص", text: "منتجات مسجّلة في هيئة الغذاء والدواء" },
  { icon: ShieldCheck, title: "مواد آمنة", text: "تركيبات مطابقة للمواصفات السعودية" },
  { icon: BadgeCheck, title: "رقابة على كل دفعة", text: "فحص قبل التغليف وتتبّع لكل رقم تشغيلة" },
];

export default async function HomePage() {
  const [categories, bestSellers, packages, testimonials, siteReviews, sections, viewer, contact] = await Promise.all([
    listCategories(),
    listBestSellers(8),
    listPackages(),
    listTestimonials(),
    listSiteReviews(),
    listSections("home"),
    getSessionUser(),
    getContactInfo(),
  ]);

  const reviews = [
    ...testimonials.map((item) => ({
      id: `t-${item.id}`,
      name: item.name,
      role: item.role ?? "عميل راحتك",
      quote: item.quote,
      rating: item.rating,
      imageUrl: item.imageUrl,
    })),
    ...siteReviews.map((item) => ({
      id: `r-${item.id}`,
      name: item.name,
      role: "عميل راحتك",
      quote: item.text,
      rating: item.rating,
      imageUrl: null,
    })),
  ];

  const whyUs = (sections["why-us"]?.items as { title: string; text: string }[] | undefined) ?? [];

  return (
    <div className="pb-4">
      <Hero
        title={String(sections["hero"]?.title ?? "نظافة تريحك.. وصيانة تريح بالك")}
        description="من منظفات مصنعة بجودة ثابتة إلى فريق تشغيل وصيانة يوصلك في وقتك. سعر المفرد للبيت وسعر الكرتون للمدارس والمنشآت، بفاتورة واحدة ومشرف مسؤول."
      />

      <EcosystemStrip />

      {/* Stats bar */}
      <section className="border-b border-border bg-secondary/40">
        <div className="mx-auto grid max-w-7xl grid-cols-2 gap-y-6 px-4 py-10 sm:grid-cols-4">
          {stats.map((stat) => (
            <div key={stat.label} className="text-center">
              <p className="text-3xl font-bold text-primary sm:text-4xl">{stat.value}</p>
              <p className="mt-1.5 text-xs leading-5 text-muted-foreground">{stat.label}</p>
            </div>
          ))}
        </div>
      </section>

      <div className="mx-auto max-w-7xl space-y-24 px-4 pt-20">
        {/* Best sellers */}
        <section>
          <SectionHeading
            title="الأكثر مبيعاً"
            subtitle="اختيارات العملاء لهذا الشهر"
            action={{ label: "عرض الكل", href: "/shop" }}
          />
          <div className="grid grid-cols-2 gap-4 md:grid-cols-3 lg:grid-cols-4">
            {bestSellers.map((product) => (
              <ProductCard
                key={product.id}
                product={{
                  slug: product.slug,
                  nameAr: product.nameAr,
                  categoryName: product.subcategory.category.nameAr,
                  categorySlug: product.subcategory.category.slug,
                  wholesaleOnly: product.wholesaleOnly,
                  wholesalePrice: product.variants[0]?.wholesalePrice ?? null,
                  image: product.images[0]?.url ?? null,
                  variants: product.variants.map((variant) => ({ retailPrice: variant.retailPrice })),
                }}
              />
            ))}
          </div>
        </section>

        {/* Categories */}
        <section>
          <SectionHeading
            title="تسوق حسب القسم"
            subtitle="كل احتياجات النظافة في مكان واحد"
            action={{ label: "كل المنتجات", href: "/shop" }}
          />
          <div className="grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-4">
            {categories.map((category) => (
              <CategoryTile
                key={category.id}
                category={{
                  slug: category.slug,
                  nameAr: category.nameAr,
                  image: category.icon,
                  count: category._count.subcategories,
                }}
              />
            ))}
          </div>
        </section>

        {/* Manufacturing / trust strip */}
        <section className="overflow-hidden rounded-2xl border border-border bg-secondary/40 md:grid md:grid-cols-2">
          <div className="relative min-h-[260px] bg-secondary">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img
              src="/brand/factory-illustration.webp"
              alt="مصنع راحتك للمنظفات وخط الإنتاج"
              width={1000}
              height={750}
              loading="eager"
              className="absolute inset-0 size-full object-cover"
            />
          </div>
          <div className="flex flex-col justify-center gap-5 p-8 sm:p-10">
            <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">من المصنع إلى منشأتك</p>
            <h2 className="text-2xl font-bold leading-snug sm:text-[30px]">جودة ثابتة، من الإنتاج إلى التغليف</h2>
            <p className="text-sm leading-8 text-muted-foreground">
              ننتج الصابون والمطهرات ومنظفات المنزل والصناعة في مصنعنا بالرياض، ونوفرها بسعر المفرد للبيت وبسعر الكرتون
              للمدارس والمساجد والفنادق. سعر واحد واضح، وتغليف آمن، وسحب واستبدال على أي دفعة غير مطابقة.
            </p>
            <ul className="space-y-3">
              {trustItems.map((item) => (
                <li key={item.title} className="flex items-start gap-3">
                  <item.icon className="mt-0.5 size-5 shrink-0 text-primary" />
                  <div>
                    <p className="text-sm font-semibold">{item.title}</p>
                    <p className="mt-0.5 text-xs leading-5 text-muted-foreground">{item.text}</p>
                  </div>
                </li>
              ))}
            </ul>
            <Link
              href="/about"
              className="inline-flex w-fit items-center gap-1.5 rounded-md border border-border px-4 py-2 text-sm font-medium transition-colors hover:border-primary hover:text-primary"
            >
              تعرف علينا أكثر
              <ArrowLeft className="size-3.5" />
            </Link>
          </div>
        </section>

        {/* Why us */}
        <section>
          <SectionHeading title={String(sections["why-us"]?.title ?? "لماذا راحتك؟")} align="center" />
          <div className="grid gap-x-8 gap-y-10 sm:grid-cols-2 md:grid-cols-3">
            {whyUs.map((item) => (
              <div key={item.title} className="rounded-xl border border-border bg-card p-6 shadow-sm">
                <CheckCircle2 className="size-6 text-primary" strokeWidth={1.75} />
                <h3 className="mt-4 text-base font-bold">{item.title}</h3>
                <p className="mt-2 text-sm leading-7 text-muted-foreground">{item.text}</p>
              </div>
            ))}
          </div>
        </section>

        {/* Packages */}
        <section>
          <SectionHeading
            title="باقات راحتك الجاهزة"
            subtitle="كرتون كامل بسعر أوفر، يوصلك لباب البيت"
            action={{ label: "كل الباقات", href: "/packages" }}
          />
          <div className="grid gap-5 md:grid-cols-3">
            {packages.slice(0, 3).map((item) => (
              <PackageCard
                key={item.id}
                item={{
                  slug: item.slug,
                  nameAr: item.nameAr,
                  description: item.description,
                  audience: item.audience,
                  price: item.price,
                  comparePrice: item.comparePrice,
                  subscriptionPrice: item.subscriptionPrice,
                  items: item.items.map((entry) => ({ productName: entry.product.nameAr, qty: entry.qty })),
                }}
              />
            ))}
          </div>
        </section>

        {/* Facility services CTA */}
        <section className="rounded-2xl border border-border bg-secondary/40 px-6 py-14 sm:px-12">
          <div className="mx-auto max-w-2xl text-center">
            <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">خدمات المنشآت</p>
            <h2 className="mt-3 text-2xl font-bold leading-snug sm:text-[30px]">تشغيل وصيانة بعقد واحد</h2>
            <p className="mt-4 text-sm leading-8 text-muted-foreground">
              عمالة نظافة مدرّبة، وصيانة سباكة وكهرباء وتكييف، وتنظيف خزانات وسجاد وواجهات. عقود شهرية وسنوية بفاتورة
              واحدة ومشرف مسؤول عن منشأتك.
            </p>
            <div className="mt-7 flex flex-wrap justify-center gap-3">
              <Button size="lg" render={<Link href="/services" />}>
                <Building2 className="size-4" />
                اطلب الخدمة
              </Button>
              <Button size="lg" variant="outline" render={<Link href="/quote" />}>
                اطلب عرض سعر
              </Button>
            </div>
            <div className="mt-8 flex flex-wrap justify-center gap-x-7 gap-y-2 text-xs text-muted-foreground">
              <span className="inline-flex items-center gap-1.5">
                <Truck className="size-3.5 text-primary" />
                توصيل داخل الرياض
              </span>
              <span className="inline-flex items-center gap-1.5">
                <BadgeCheck className="size-3.5 text-primary" />
                سعر المصنع
              </span>
              <span className="inline-flex items-center gap-1.5">
                <Wrench className="size-3.5 text-primary" />
                فريق صيانة متكامل
              </span>
            </div>
          </div>
        </section>

        {reviews.length > 0 ? (
          <section>
            <SectionHeading title="آراء عملائنا" subtitle="تجارب حقيقية من منشآت وبيوت" align="center" />
            <ReviewsCarousel>
              {reviews.map((item) => (
                <figure
                  key={item.id}
                  className="group flex min-w-[86%] snap-center flex-col rounded-2xl border border-border bg-card p-6 shadow-sm transition-all hover:-translate-y-1 hover:border-primary/40 hover:shadow-md sm:min-w-[48%] lg:min-w-[31%]"
                >
                  <div className="mb-4 flex items-start justify-between gap-3">
                    <span className="flex size-10 items-center justify-center rounded-xl bg-primary/10 text-primary">
                      <Quote className="size-5" />
                    </span>
                    <div dir="ltr" className="flex gap-0.5">
                      {[1, 2, 3, 4, 5].map((star) => (
                        <Star
                          key={star}
                          className={cn("size-3.5", star <= item.rating ? "fill-gold text-gold" : "text-muted-foreground/25")}
                        />
                      ))}
                    </div>
                  </div>
                  <blockquote className="flex-1 text-sm leading-8 text-foreground/85">«{item.quote}»</blockquote>
                  <figcaption className="mt-5 flex items-center gap-3 border-t border-border pt-4">
                    <span className="flex size-10 shrink-0 items-center justify-center overflow-hidden rounded-full bg-primary/10 text-sm font-bold text-primary">
                      {item.imageUrl ? <img src={item.imageUrl} alt={item.name} className="size-full object-cover" /> : item.name.slice(0, 1)}
                    </span>
                    <span className="min-w-0">
                      <span className="block truncate text-sm font-semibold">{item.name}</span>
                      <span className="block truncate text-xs text-muted-foreground">{item.role}</span>
                    </span>
                  </figcaption>
                </figure>
              ))}
            </ReviewsCarousel>
          </section>
        ) : null}

        <section id="add-review" className="mx-auto max-w-3xl">
          {viewer ? (
            <SiteReviewForm defaultName={viewer.name} />
          ) : (
            <div className="rounded-2xl border border-dashed border-border bg-secondary/30 px-6 py-8 text-center">
              <p className="text-sm font-medium">تحب تشاركنا رأيك؟</p>
              <p className="mt-1 text-xs text-muted-foreground">سجل دخولك عشان تضيف رأيك ويظهر هنا.</p>
              <Button className="mt-4" render={<Link href="/account" />}>
                سجل الدخول
              </Button>
            </div>
          )}
        </section>

        <section className="rounded-2xl bg-primary px-6 py-14 text-center text-primary-foreground sm:px-12">
          <h2 className="text-2xl font-bold sm:text-3xl">محتاج مساعدة في اختيار المنتجات؟</h2>
          <p className="mx-auto mt-3 max-w-md text-sm leading-7 text-primary-foreground/75">
            فريق راحتك يرد عليك على واتساب من 9 صباحاً إلى 9 مساءً، ويساعدك في حساب احتياج منشأتك على الكرتون.
          </p>
          <Button
            className="mt-7 bg-gold px-6 text-base font-semibold text-gold-foreground hover:bg-gold/90"
            render={<a href={`https://wa.me/${contact.whatsapp}`} />}
          >
            <MessageCircle className="size-4" />
            تواصل واتساب
          </Button>
        </section>
      </div>
    </div>
  );
}
