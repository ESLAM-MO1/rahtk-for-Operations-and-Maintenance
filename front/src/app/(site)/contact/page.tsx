import type { Metadata } from "next";
import { Clock, MessageCircle } from "lucide-react";
import { ContactForm } from "@/components/forms/contact-form";
import { Button } from "@/components/ui/button";
import { getContactInfo } from "@/modules/content/queries";

export const metadata: Metadata = {
  title: "تواصل معنا",
  description: "بيانات التواصل مع راحتك للتشغيل والصيانة ومصنع المنظفات في الرياض.",
};

export const dynamic = "force-dynamic";

export default async function ContactPage() {
  const contact = await getContactInfo();
  const contactRows = [
    { title: "الهاتف", value: contact.phone, href: `tel:${contact.phone}` },
    { title: "واتساب", value: "تواصل فوري", href: `https://wa.me/${contact.whatsapp}` },
    { title: "البريد", value: contact.email, href: `mailto:${contact.email}` },
    { title: "الموقع", value: contact.address },
  ];
  return (
    <div className="mx-auto max-w-7xl space-y-14 px-4 py-10">
      <header className="max-w-3xl space-y-3">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">تواصل معنا</p>
        <h1 className="text-3xl font-bold sm:text-4xl">تواصل معنا</h1>
        <p className="text-base leading-8 text-muted-foreground">
          عندك سؤال عن منتج، طلب جملة، أو خدمة تشغيل؟ اختر الطريقة الأسرع لك.
        </p>
      </header>

      <dl className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {contactRows.map((item) => {
          const inner = (
            <>
              <dt className="text-xs font-semibold text-muted-foreground">{item.title}</dt>
              <dd className="mt-2 text-base font-bold">{item.value}</dd>
            </>
          );
          const className =
            "rounded-xl border border-border bg-card p-5 shadow-sm transition-colors hover:border-primary/40";
          return item.href ? (
            <a key={item.title} href={item.href} className={className}>
              {inner}
            </a>
          ) : (
            <div key={item.title} className={className}>
              {inner}
            </div>
          );
        })}
      </dl>

      <div className="grid gap-10 lg:grid-cols-[1.5fr_1fr]">
        <section className="rounded-xl border border-border bg-card p-6 shadow-sm sm:p-8">
          <h2 className="mb-1 text-lg font-bold">أرسل رسالة</h2>
          <p className="mb-6 text-sm text-muted-foreground">نرد خلال ساعات العمل على نفس رقم الجوال.</p>
          <ContactForm />
        </section>

        <aside className="space-y-8">
          <div className="rounded-xl border border-border bg-card p-6 shadow-sm">
            <h2 className="flex items-center gap-2 font-bold">
              <Clock className="size-5 text-primary" strokeWidth={1.5} />
              ساعات العمل
            </h2>
            <ul className="mt-4 space-y-2 text-sm text-muted-foreground">
              <li className="flex justify-between border-b border-border py-2"><span>الأحد - الخميس</span><span className="font-semibold text-foreground">9:00 ص - 6:00 م</span></li>
              <li className="flex justify-between border-b border-border py-2"><span>السبت</span><span className="font-semibold text-foreground">10:00 ص - 3:00 م</span></li>
              <li className="flex justify-between py-2"><span>الجمعة</span><span className="font-semibold text-foreground">مغلق</span></li>
            </ul>
          </div>
          <div className="rounded-xl border border-border bg-card p-6 shadow-sm">
            <h2 className="font-bold">طلب جملة سريع؟</h2>
            <p className="mt-2 text-sm text-muted-foreground">استخدم نموذج عرض السعر ووصلنا بالكميات مباشرة.</p>
            <Button className="mt-4" variant="outline" render={<a href="/quote" />}>عرض سعر</Button>
          </div>
          <a
            href={`https://wa.me/${contact.whatsapp}`}
            className="inline-flex items-center gap-2 rounded-xl border border-border bg-card px-5 py-3 text-sm font-semibold text-primary shadow-sm transition-colors hover:bg-secondary"
          >
            <MessageCircle className="size-4" />
            راسلنا على واتساب
          </a>
        </aside>
      </div>
    </div>
  );
}
