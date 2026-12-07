import type { Metadata } from "next";
import { Gift, MessageCircle, Phone, Share2, Sparkles } from "lucide-react";
import { ReferralForm } from "@/components/forms/referral-form";
import { env } from "@/lib/env";

export const metadata: Metadata = {
  title: "استمارة ترشيح عميل",
  description: "رشّح عميلاً من معارفك وتستفيد من خدمات راحتك للتشغيل والصيانة.",
};

export const dynamic = "force-dynamic";

const steps = [
  { icon: Share2, text: "عبّئ بياناتك وبيانات من ترشحهم." },
  { icon: Phone, text: "نتواصل معهم مباشرة لعرض خدماتنا." },
  { icon: Gift, text: "تبدأ التعامل معنا بخصم خاص على أول عقد." },
];

export default async function ReferralPage() {
  const shareText = encodeURIComponent(
    "خدمات راحتك للتشغيل والصيانة — نظافة وصيانة احترافية. رشح عميلاً واستفد من خصم أول عقد.",
  );
  const shareUrl = encodeURIComponent(`${env.APP_URL}/referral`);

  return (
    <div className="mx-auto max-w-4xl space-y-12 px-4 py-10">
      <header className="max-w-3xl space-y-4">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">
          استمارة ترشيح عميل
        </p>
        <h1 className="text-3xl font-bold sm:text-4xl">رشّح عميلاً — واربح معاً</h1>
        <p className="text-base leading-8 text-muted-foreground">
          تعرف شخصاً يحتاج خدمات نظافة أو صيانة؟ رشّحه من هنا من جوالك، ونتواصل معه مباشرة لعرض خدماتنا.
          عميلك يحصل على عرض مميز، وأنت تستفيد من خصم على أول عقد لك.
        </p>
        <div className="flex flex-wrap gap-3 pt-1">
          <a
            href={`https://wa.me/?text=${shareText}%20${shareUrl}`}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 rounded-lg bg-primary px-5 py-2.5 text-sm font-semibold text-primary-foreground transition-colors hover:bg-primary/90"
          >
            <MessageCircle className="size-4" />
            شارك الرابط واتساب
          </a>
          <a
            href={`mailto:?subject=${encodeURIComponent("ترشيح عميل — راحتك")}&body=${shareText}%20${shareUrl}`}
            className="inline-flex items-center gap-2 rounded-lg border border-border bg-card px-5 py-2.5 text-sm font-semibold transition-colors hover:bg-secondary/60"
          >
            شارك بالبريد
          </a>
        </div>
      </header>

      <section className="grid gap-3 sm:grid-cols-3">
        {steps.map((step, index) => (
          <div key={step.text} className="rounded-xl border border-border bg-card p-5 shadow-sm">
            <span className="grid size-9 place-items-center rounded-full bg-primary/10 text-primary">
              <step.icon className="size-4.5" strokeWidth={1.8} />
            </span>
            <p className="mt-3 text-sm font-semibold">الخطوة {index + 1}</p>
            <p className="mt-1 text-xs leading-6 text-muted-foreground">{step.text}</p>
          </div>
        ))}
      </section>

      <section className="rounded-2xl border border-border bg-card p-5 shadow-sm sm:p-8">
        <div className="mb-6 flex items-center gap-2">
          <Sparkles className="size-5 text-primary" strokeWidth={1.8} />
          <h2 className="text-lg font-bold">استمارة الترشيح</h2>
        </div>
        <ReferralForm />
      </section>
    </div>
  );
}
