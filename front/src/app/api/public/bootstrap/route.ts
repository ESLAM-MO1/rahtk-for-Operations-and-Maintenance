import { NextResponse } from "next/server";
import { db } from "@/lib/db";
import { absoluteImageUrl } from "@/lib/media";
import { listBestSellers, listCategories } from "@/modules/catalog/queries";
import {
  getSetting,
  listFaqs,
  listPackages,
  listSections,
  listSiteReviews,
  listTestimonials,
} from "@/modules/content/queries";

export const dynamic = "force-dynamic";

const art: Record<string, string> = {
  home: "/brand/pkg-home.webp",
  school: "/brand/pkg-school.webp",
  mosque: "/brand/pkg-mosque.webp",
  hotel: "/brand/pkg-hotel.webp",
  restaurant: "/brand/pkg-hotel.webp",
  car: "/brand/pkg-car.webp",
  "personal-care": "/brand/pkg-home.webp",
  disinfectants: "/brand/pkg-mosque.webp",
  laundry: "/brand/pkg-home.webp",
  "home-cleaning": "/brand/pkg-home.webp",
  "insect-control": "/brand/pkg-home.webp",
  institutional: "/brand/pkg-school.webp",
  "car-care": "/brand/pkg-car.webp",
  industrial: "/brand/factory-banner.webp",
};

const modeLabels: Record<string, string> = {
  onsite: "حضوري",
  online: "عبر الإنترنت",
  hybrid: "هجين",
};

const typeLabels: Record<string, string> = {
  full_time: "دوام كامل",
  part_time: "دوام جزئي",
  remote: "عن بُعد",
  contract: "عقد خدمات",
};

export async function GET() {
  const [categories, products, packages, faqs, sections, testimonials, reviews, jobs, courses, whatsapp] =
    await Promise.all([
      listCategories(),
      listBestSellers(8),
      listPackages(),
      listFaqs("general"),
      listSections("home"),
      listTestimonials(),
      listSiteReviews(),
      db.job.findMany({ where: { isActive: true }, orderBy: { position: "asc" } }),
      db.trainingCourse.findMany({ where: { isActive: true }, orderBy: { position: "asc" } }),
      getSetting<string>("whatsappNumber", "966500000000"),
    ]);

  const heroSection = sections.hero as Record<string, unknown> | undefined;
  const heroTitle =
    typeof heroSection?.title === "string" ? heroSection.title : undefined;

  const payload = {
    generatedAt: new Date().toISOString(),
    heroTitle,
    whatsapp: `https://wa.me/${whatsapp}`,
    sections,
    stats: [
      { value: "+١٢", label: "سنة في التصنيع والتشغيل" },
      { value: "+٤٠٠", label: "منشأة ومدرسة تخدمها راحتك" },
      { value: "٨", label: "أقسام منتجات وشعبة جملة" },
      { value: "٧ أيام", label: "ضمان استرجاع على كل طلب" },
    ],
    packages: packages.map((item) => ({
      slug: item.slug,
      nameAr: item.nameAr,
      audience: item.audience,
      description: item.description ?? "",
      price: item.price,
      comparePrice: item.comparePrice,
      subscriptionPrice: item.subscriptionPrice,
      imageUrl: item.imageUrl
        ? absoluteImageUrl(item.imageUrl)
        : (art[item.audience] ?? art.home),
      itemsCount: item.items.length,
      items: item.items.map((row) => ({
        productName: row.product.nameAr,
        qty: row.qty,
        size: row.variant?.size ?? null,
        scent: row.variant?.scent ?? null,
      })),
    })),
    products: products.map((item) => ({
      nameAr: item.nameAr,
      category: item.subcategory.category.nameAr,
      price: item.variants[0]?.retailPrice ?? 0,
      imageUrl: item.images[0]
        ? absoluteImageUrl(item.images[0].url)
        : (art[item.subcategory.category.slug] ?? art.home),
    })),
    categories: categories.map((item) => ({
      slug: item.slug,
      nameAr: item.nameAr,
      tagline: item.tagline ?? "",
      imageUrl: item.icon ? absoluteImageUrl(item.icon) : "",
      count: item._count.subcategories,
    })),
    faqs: faqs.map((item) => ({ question: item.question, answer: item.answer })),
    jobs: jobs.map((item) => ({
      title: item.title,
      department: item.department,
      city: item.city,
      type: typeLabels[item.employmentType] ?? item.employmentType,
      salary: item.salaryRange ?? "حسب الخبرة",
      description: item.description,
      requirements: item.requirements,
    })),
    courses: courses.map((item) => ({
      title: item.title,
      category: item.category,
      duration: item.duration,
      mode: modeLabels[item.mode] ?? item.mode,
      seats: String(item.seats),
      venue: item.venue ?? item.city,
      price: item.price === 0 ? "مجانية" : `${item.price / 100} ر.س`,
      description: item.description,
    })),
    reviews: [
      ...testimonials.map((item) => ({ name: item.name, role: item.role ?? "عميل راحتك", quote: item.quote })),
      ...reviews.map((item) => ({ name: item.name, role: "عميل راحتك", quote: item.text })),
    ],
  };

  return NextResponse.json(payload, {
    headers: {
      "Access-Control-Allow-Origin": "*",
      "Cache-Control": "no-store",
    },
  });
}
