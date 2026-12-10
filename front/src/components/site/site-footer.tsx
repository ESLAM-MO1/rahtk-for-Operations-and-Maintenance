import Link from "next/link";
import { Logo } from "@/components/site/logo";
import { SocialIcons } from "@/components/site/social-icons";
import { storeCategories } from "@/components/site/nav";
import { NewsletterForm } from "@/components/site/newsletter-form";
import { Phone, Mail, MapPin } from "lucide-react";
import type { ContactInfo, SocialLink } from "@/modules/content/queries";

const companyLinks = [
  { label: "من نحن", href: "/about" },
  { label: "الملف التعريفي", href: "/profile" },
  { label: "الجودة والشهادات", href: "/quality" },
  { label: "الباقات الجاهزة", href: "/packages" },
  { label: "عروض الجملة", href: "/wholesale" },
  { label: "اطلب عرض سعر", href: "/quote" },
  { label: "رشّح عميلاً", href: "/referral" },
  { label: "الوظائف", href: "/careers" },
  { label: "التدريب والتأهيل", href: "/training" },
];

const serviceLinks = [
  { label: "عمال نظافة", href: "/services/cleaning" },
  { label: "صيانة عامة", href: "/services/maintenance" },
  { label: "تنظيف خزانات وسجاد", href: "/services/deep-cleaning" },
  { label: "تواصل معنا", href: "/contact" },
];

const paymentRow = ["مدى", "Visa", "Mastercard", "الدفع عند الاستلام", "تحويل بنكي"];

export function SiteFooter({ contact, social }: { contact: ContactInfo; social: SocialLink[] }) {
  return (
    <footer className="mt-auto border-t border-border bg-secondary/40">
      <div className="mx-auto grid max-w-7xl gap-10 px-4 py-14 md:grid-cols-2 lg:grid-cols-4">
        <div className="space-y-5">
          <Logo className="h-[72px] w-[72px]" />
          <p className="max-w-xs text-sm leading-7 text-muted-foreground">
            مصنع راحتك للمنظفات وشركة تشغيل وصيانة. نظافة تريحك.. وصيانة تريح بالك.
          </p>
          <div className="space-y-2 text-sm text-muted-foreground">
            <a href={`tel:${contact.phone}`} className="flex items-center gap-2 hover:text-foreground">
              <Phone className="size-4 text-primary" />
              {contact.phone}
            </a>
            <a href={`https://wa.me/${contact.whatsapp}`} className="flex items-center gap-2 hover:text-foreground">
              <Phone className="size-4 text-primary" />
              واتساب
            </a>
            <a href={`mailto:${contact.email}`} className="flex items-center gap-2 hover:text-foreground">
              <Mail className="size-4 text-primary" />
              {contact.email}
            </a>
            <span className="flex items-center gap-2">
              <MapPin className="size-4 text-primary" />
              {contact.address}
            </span>
          </div>
          <div className="pt-1">
            <SocialIcons links={social} />
          </div>
        </div>

        <div>
          <h3 className="mb-4 text-sm font-semibold">أقسام المتجر</h3>
          <ul className="space-y-2.5 text-sm text-muted-foreground">
            {storeCategories.map((item) => (
              <li key={item.href}>
                <Link href={item.href} className="inline-block hover:text-foreground hover:underline underline-offset-4">
                  {item.label}
                </Link>
              </li>
            ))}
          </ul>
        </div>

        <div>
          <h3 className="mb-4 text-sm font-semibold">الشركة</h3>
          <ul className="space-y-2.5 text-sm text-muted-foreground">
            {companyLinks.map((item) => (
              <li key={item.href}>
                <Link href={item.href} className="inline-block hover:text-foreground hover:underline underline-offset-4">
                  {item.label}
                </Link>
              </li>
            ))}
          </ul>
        </div>

        <div>
          <h3 className="mb-4 text-sm font-semibold">خدمات التشغيل والصيانة</h3>
          <ul className="space-y-2.5 text-sm text-muted-foreground">
            {serviceLinks.map((item) => (
              <li key={item.href}>
                <Link href={item.href} className="inline-block hover:text-foreground hover:underline underline-offset-4">
                  {item.label}
                </Link>
              </li>
            ))}
          </ul>
        </div>
      </div>

      {/* ── النشرة البريدية ────────────────────────────────────── */}
      <div className="border-t border-border bg-background">
        <div className="mx-auto grid max-w-7xl gap-6 px-4 py-10 lg:grid-cols-2 lg:items-center">
          <div>
            <h3 className="text-lg font-bold">النشرة البريدية</h3>
            <p className="mt-1.5 max-w-md text-sm leading-7 text-muted-foreground">
              اشترك ليصلك بريدك الإلكتروني أحدث العروض والباقات والتخفيضات — بدون رسائل مزعجة.
            </p>
          </div>
          <NewsletterForm source="footer" />
        </div>
      </div>

      {/* ── رؤية 2030 — شريط سفلي أخضر داكن مثل الموقع المرجعي ─────── */}
      <div className="bg-[#09372C] text-white/90">
        <div dir="ltr" className="mx-auto flex max-w-7xl flex-col items-center justify-between gap-6 px-4 py-7 sm:flex-row sm:items-center">
          {/* شعار شفاف عالي الدقة بدون خلفية مربعة باهتة */}
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img
            src="/brand/vision2030.png"
            alt="رؤية المملكة العربية السعودية 2030"
            title="رؤية المملكة العربية السعودية 2030"
            width={1376}
            height={952}
            className="h-20 w-auto max-w-[220px] object-contain sm:h-24"
          />
          <div className="flex flex-col items-center gap-3 sm:items-end">
            <p className="text-xs">© {new Date().getFullYear()} راحتك للتشغيل والصيانة. جميع الحقوق محفوظة.</p>
            <p className="flex flex-wrap justify-center gap-x-3 gap-y-1 text-[11px]">
              {paymentRow.map((item) => (
                <span key={item} className="rounded border border-white/20 bg-white/10 px-2 py-1">
                  {item}
                </span>
              ))}
            </p>
          </div>
        </div>
      </div>
    </footer>
  );
}
