import "server-only";
import { db } from "@/lib/db";

export type SectionPayload = Record<string, unknown>;

export async function listSections(pageSlug: string) {
  const rows = await db.section.findMany({
    where: { pageSlug },
    orderBy: { position: "asc" },
  });
  return rows.reduce<Record<string, SectionPayload>>((acc, row) => {
    acc[row.key] = row.payload as SectionPayload;
    return acc;
  }, {});
}

export async function listPackages() {
  return db.package.findMany({
    where: { isActive: true },
    orderBy: { position: "asc" },
    include: {
      items: {
        include: {
          product: { select: { nameAr: true } },
          variant: true,
        },
      },
    },
  });
}

export async function listTestimonials() {
  return db.testimonial.findMany({ where: { isActive: true }, orderBy: { position: "asc" } });
}

export async function listSiteReviews() {
  return db.siteReview.findMany({ where: { status: "approved" }, orderBy: { createdAt: "desc" }, take: 9 });
}

export async function listFaqs(scope = "general") {
  return db.faq.findMany({ where: { scope, isActive: true }, orderBy: { position: "asc" } });
}

export async function listCertificates() {
  return db.certificate.findMany({ orderBy: { position: "asc" } });
}

export async function getSetting<T>(key: string, fallback: T): Promise<T> {
  const row = await db.setting.findUnique({ where: { key } });
  return (row?.value as T | undefined) ?? fallback;
}

export type ContactInfo = {
  whatsapp: string;
  phone: string;
  email: string;
  address: string;
};

export type SocialLink = {
  key: string;
  label: string;
  url: string;
};

const socialPlatforms = [
  { key: "facebook", label: "فيسبوك" },
  { key: "twitter", label: "تويتر (إكس)" },
  { key: "linkedin", label: "لينكدإن" },
  { key: "youtube", label: "يوتيوب" },
  { key: "whatsapp", label: "واتساب" },
  { key: "instagram", label: "إنستجرام" },
  { key: "snapchat", label: "سنابشات" },
  { key: "telegram", label: "تيليجرام" },
  { key: "googlePlay", label: "جوجل بلاي" },
] as const;

export async function getSocialLinks(): Promise<SocialLink[]> {
  const rows = await db.setting.findMany({
    where: { key: { startsWith: "social." } },
  });
  const values = new Map(rows.map((row) => [row.key.slice("social.".length), String(row.value).trim()]));
  return socialPlatforms
    .map((platform) => ({ key: platform.key, label: platform.label, url: values.get(platform.key) ?? "" }))
    .filter((link) => link.url.length > 0);
}

export async function getContactInfo(): Promise<ContactInfo> {
  const rows = await db.setting.findMany({
    where: {
      key: {
        in: ["whatsappNumber", "contact.whatsapp", "contact.phone", "contact.email", "contact.address"],
      },
    },
  });
  const values = new Map(rows.map((row) => [row.key, String(row.value)]));
  return {
    whatsapp: values.get("whatsappNumber") ?? values.get("contact.whatsapp") ?? "966500000000",
    phone: values.get("contact.phone") ?? "0555555555",
    email: values.get("contact.email") ?? "info@rahtk.sa",
    address: values.get("contact.address") ?? "الرياض، المملكة العربية السعودية",
  };
}
