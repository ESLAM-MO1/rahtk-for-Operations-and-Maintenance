import Link from "next/link";
import { ArrowLeft, BadgeCheck, Factory, Headset, Truck } from "lucide-react";
import { Button } from "@/components/ui/button";

const heroHighlights = [
  { icon: Factory, title: "من مصنعنا بالرياض", text: "جودة ثابتة على كل كرتون" },
  { icon: Truck, title: "توصيل سريع", text: "داخل الرياض وخارجها" },
  { icon: BadgeCheck, title: "سعر جملة", text: "للمدارس والمنشآت" },
  { icon: Headset, title: "فريق جاهز", text: "تشغيل وصيانة بعقد واحد" },
];

export function Hero({ title, description }: { title: string; description: string }) {
  return (
    <section className="relative overflow-hidden bg-primary text-primary-foreground" dir="rtl">
      {/* Soft radial glow + subtle grid texture */}
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 bg-[radial-gradient(70%_60%_at_10%_10%,rgba(255,255,255,0.12),transparent_55%)]"
      />
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 opacity-[0.04]"
        style={{
          backgroundImage:
            "linear-gradient(rgba(255,255,255,0.35) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,0.35) 1px, transparent 1px)",
          backgroundSize: "48px 48px",
        }}
      />

      <div className="relative mx-auto grid max-w-7xl items-center gap-10 px-4 py-16 lg:grid-cols-[1.1fr_0.9fr] lg:gap-14 lg:py-20">
        <div>
          <span className="inline-flex items-center gap-2 rounded-full border border-white/20 bg-white/10 px-3 py-1 text-xs font-medium tracking-wide backdrop-blur-sm">
            <BadgeCheck className="size-3.5" />
            مصنع سعودي معتمد
          </span>
          <h1 className="mt-6 text-[30px] font-bold leading-[1.2] sm:text-4xl lg:text-[52px]">{title}</h1>
          <p className="mt-5 max-w-xl text-base leading-8 text-primary-foreground/80 sm:text-lg">{description}</p>

          <div className="mt-8 flex flex-wrap gap-3">
            <Button size="lg" variant="secondary" render={<Link href="/shop" />}>
              تسوق الآن
              <ArrowLeft className="size-4" />
            </Button>
            <Button
              size="lg"
              variant="outline"
              className="border-white/30 bg-white/5 text-primary-foreground hover:bg-white/10 hover:text-primary-foreground"
              render={<Link href="/quote" />}
            >
              اطلب عرض سعر
            </Button>
          </div>

          <ul className="mt-10 grid grid-cols-2 gap-x-6 gap-y-5 border-t border-white/15 pt-6 sm:grid-cols-4">
            {heroHighlights.map((item) => (
              <li key={item.title} className="flex items-start gap-2.5">
                <item.icon className="mt-0.5 size-5 shrink-0 text-gold" strokeWidth={1.5} />
                <div className="min-w-0">
                  <p className="text-xs font-semibold text-primary-foreground">{item.title}</p>
                  <p className="mt-0.5 text-[11px] leading-5 text-primary-foreground/60">{item.text}</p>
                </div>
              </li>
            ))}
          </ul>
        </div>

        {/* Right-side visual: delivery & maintenance illustration */}
        <div className="relative hidden lg:block">
          <div className="relative overflow-hidden rounded-2xl border border-white/10 bg-white shadow-2xl">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img
              src="/brand/hero-delivery.webp"
              alt="سيارة راحتك للتوصيل والتشغيل والصيانة"
              width={1000}
              height={1000}
              loading="eager"
              fetchPriority="high"
              className="aspect-square w-full object-contain"
            />
            {/* Floating badge */}
            <div className="absolute bottom-6 start-6 rounded-lg border border-white/15 bg-primary/90 px-4 py-3 shadow-lg backdrop-blur">
              <p className="text-[11px] font-medium text-gold">سعر المصنع مباشرة</p>
              <p className="text-sm font-semibold text-primary-foreground">بدون وسطاء</p>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
