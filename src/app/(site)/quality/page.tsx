import type { Metadata } from "next";
import Link from "next/link";
import { Beaker, BadgeCheck, ClipboardCheck, ShieldCheck } from "lucide-react";
import { Button } from "@/components/ui/button";
import { SectionHeading } from "@/components/shop/section-heading";
import { listCertificates } from "@/modules/content/queries";

export const metadata: Metadata = {
  title: "الجودة والشهادات",
  description: "معايير الجودة في مصنع راحتك: تراخيص، اختبارات، وتتبع دفعات الإنتاج.",
};

export const dynamic = "force-dynamic";

export default async function QualityPage() {
  const certificates = await listCertificates();

  return (
    <div className="mx-auto max-w-7xl space-y-16 px-4 py-10">
      <header className="max-w-3xl space-y-4">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">الجودة</p>
        <h1 className="text-3xl font-bold leading-tight sm:text-4xl">الجودة ليست شعاراً، بل إجراءات</h1>
        <p className="text-base leading-8 text-muted-foreground">
          كل دفعة إنتاج تمر بفحص المواد الخام، ضبط التركيبة، واختبار العبوة قبل التوزيع. ونحتفظ بسجل لكل دفعة يربطها
          بتاريخ الإنتاج والمواد المستخدمة.
        </p>
      </header>

      <section>
        <div className="grid gap-8 text-center md:grid-cols-2 lg:grid-cols-4">
          {[
            { icon: Beaker, title: "فحص المواد الخام", text: "شهادة تحليل لكل مورد قبل الاستلام." },
            { icon: ClipboardCheck, title: "ضبط التركيبة", text: "نسب مقاسة ومطابقة لبطاقة المنتج." },
            { icon: BadgeCheck, title: "اختبار العبوة", text: "تحقق من الإغلاق وسلامة الملصق." },
            { icon: ShieldCheck, title: "تتبع الدفعات", text: "رقم دفعة لكل منتج يسهل تتبعه." },
          ].map((item) => (
            <div key={item.title} className="rounded-xl border border-border bg-card p-6 shadow-sm">
              <item.icon className="mx-auto size-8 text-primary" strokeWidth={1.4} />
              <h2 className="mt-4 text-base font-bold">{item.title}</h2>
              <p className="mt-2 text-sm leading-6 text-muted-foreground">{item.text}</p>
            </div>
          ))}
        </div>
      </section>

      {certificates.length > 0 ? (
        <section className="border-t pt-10">
          <SectionHeading title="الشهادات" subtitle="مستندات رسمية سارية" />
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {certificates.map((item) => (
              <figure key={item.id} className="rounded-xl border border-border bg-card p-4 shadow-sm">
                <div className="aspect-[4/3] rounded-lg bg-gradient-to-br from-secondary to-accent" />
                <figcaption className="mt-3">
                  <p className="text-sm font-bold">{item.title}</p>
                  {item.issuer ? <p className="text-xs text-muted-foreground">{item.issuer}</p> : null}
                </figcaption>
              </figure>
            ))}
          </div>
        </section>
      ) : (
        <section className="rounded-2xl border border-border bg-card p-8 text-center shadow-sm">
          <p className="font-bold">صور الشهادات تُضاف من لوحة التحكم</p>
          <p className="mx-auto mt-1 max-w-xl text-sm leading-7 text-muted-foreground">
            نعرض هنا تراخيص وزارة الصناعة وشهادات الغذاء والدواء فور رفعها من لوحة الإدارة.
          </p>
        </section>
      )}

      <section className="grid gap-10 rounded-2xl border border-border bg-card p-6 shadow-sm lg:grid-cols-2 lg:p-10">
        <div>
          <h2 className="text-xl font-bold">أسئلة عن الجودة</h2>
          <div className="mt-5 space-y-5 text-sm">
            <div>
              <p className="font-bold">هل المنتجات مسجلة؟</p>
              <p className="mt-1 leading-6 text-muted-foreground">نعم، التسجيل يتم عبر الهيئة العامة للغذاء والدواء، وتُحدَّث البيانات دورياً.</p>
            </div>
            <div>
              <p className="font-bold">ماذا لو وصل منتج تالف؟</p>
              <p className="mt-1 leading-6 text-muted-foreground">نستبدله أو نرجع المبلغ خلال 7 أيام، مع تصوير العبوة عند الاستلام.</p>
            </div>
            <div>
              <p className="font-bold">هل تتوفر بيانات سلامة المنتج (SDS)؟</p>
              <p className="mt-1 leading-6 text-muted-foreground">نوفرها للعملاء المؤسسيين عند الطلب عبر صفحة التواصل.</p>
            </div>
          </div>
        </div>
        <div className="self-start rounded-xl bg-secondary/40 p-6 lg:p-8">
          <h2 className="text-xl font-bold">تحتاج ملف جودة لمنشأتك؟</h2>
          <p className="mt-2 text-sm leading-7 text-muted-foreground">
            نرسل لك الشهادات وبيانات السلامة ومواصفات المنتجات بصيغة PDF لعرضها في المناقصات.
          </p>
          <div className="mt-5 flex gap-3">
            <Button variant="outline" render={<Link href="/contact" />}>اطلب الملف</Button>
            <Button render={<Link href="/quote" />}>عرض سعر</Button>
          </div>
        </div>
      </section>
    </div>
  );
}
