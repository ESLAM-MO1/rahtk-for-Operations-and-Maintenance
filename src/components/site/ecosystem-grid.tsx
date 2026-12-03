"use client";

import Link from "next/link";
import { ExternalLink, Smartphone, Store, Truck, Gavel, ClipboardCheck, GraduationCap, Layers } from "lucide-react";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

export type Platform = {
  id: string;
  name: string;
  tagline: string;
  description: string;
  url: string;
  icon: React.ComponentType<{ className?: string }>;
  accent: "green" | "navy" | "gold" | "slate";
  apps: { label: string; googlePlay?: string; appStore?: string }[];
};

const platforms: Platform[] = [
  {
    id: "fatoora",
    name: "منصة فاتورة راحتك",
    tagline: "تسوق ومنتجات وخدمات بفاتورة واحدة",
    description: "الوجهة الرئيسية لمنتجات النظافة والصيانة والباقات الجاهزة للمنازل والمنشآت.",
    url: "https://rahtk.sa",
    icon: Store,
    accent: "green",
    apps: [{ label: "تحميل تطبيق فاتورة راحتك" }],
  },
  {
    id: "shipping",
    name: "منصة شحن راحتك",
    tagline: "حلول شحن وتوصيل ذكية",
    description: "ربط المرسلين بالسائقين والعمليات اللوجستية لتوصيل الطلبات بكفاءة داخل وخارج الرياض.",
    url: "https://rahtk.net",
    icon: Truck,
    accent: "navy",
    apps: [{ label: "تحميل تطبيق شحن راحتك" }],
  },
  {
    id: "injaza",
    name: "منصة إنجاز راحتك",
    tagline: "إدارة المشاريع والتشغيل",
    description: "تابع فرق الصيانة والنظافة والمشاريع بأدوات إدارية واضحة وفعالة.",
    url: "https://injaza.com",
    icon: ClipboardCheck,
    accent: "gold",
    apps: [{ label: "تحميل تطبيق إنجاز راحتك" }],
  },
  {
    id: "mzadr",
    name: "منصة مزاد راحتك",
    tagline: "مزادات وفرص توريد",
    description: "منصة المزادات لعرض وطلب منتجات وتوريدات بشفافية وتنافسية.",
    url: "https://mzadr.com",
    icon: Gavel,
    accent: "slate",
    apps: [{ label: "تحميل تطبيق مزاد راحتك" }],
  },
  {
    id: "rahtk-orders",
    name: "تطبيق راحتك لطلبات",
    tagline: "السوق الخاص بخدمات راحتك",
    description: "ثلاثة تطبيقات متكاملة: تطبيق التاجر، تطبيق العميل، وتطبيق السائق.",
    url: "#",
    icon: Smartphone,
    accent: "green",
    apps: [
      { label: "تحميل تطبيق التاجر" },
      { label: "تحميل تطبيق العميل" },
      { label: "تحميل تطبيق السائق" },
    ],
  },
  {
    id: "platforms",
    name: "تطبيق منصات راحتك",
    tagline: "جميع المنصات في مكان واحد",
    description: "تطبيق موحّد للوصول إلى كل منصات وتطبيقات راحتك من شاشة واحدة.",
    url: "#",
    icon: Layers,
    accent: "navy",
    apps: [{ label: "تحميل تطبيق منصات راحتك" }],
  },
  {
    id: "mithaq",
    name: "أكاديمية ميثاق",
    tagline: "تدريب وتأهيل وتطوير",
    description: "الأكاديمية التدريبية لرفع كفاءة فرق التشغيل والصيانة والنظافة.",
    url: "https://mithaqd.com",
    icon: GraduationCap,
    accent: "gold",
    apps: [{ label: "تحميل تطبيق أكاديمية ميثاق" }],
  },
];

const accentStyles = {
  green: {
    badge: "bg-primary/10 text-primary",
    icon: "bg-primary text-primary-foreground",
    link: "hover:text-primary",
    store: "border-primary/20 bg-primary/5 text-primary hover:bg-primary/10",
  },
  navy: {
    badge: "bg-brand-blue/10 text-brand-blue",
    icon: "bg-brand-blue text-white",
    link: "hover:text-brand-blue",
    store: "border-brand-blue/20 bg-brand-blue/5 text-brand-blue hover:bg-brand-blue/10",
  },
  gold: {
    badge: "bg-gold/15 text-gold-foreground",
    icon: "bg-gold text-gold-foreground",
    link: "hover:text-gold-foreground/80",
    store: "border-gold/20 bg-gold/5 text-gold-foreground hover:bg-gold/10",
  },
  slate: {
    badge: "bg-muted text-muted-foreground",
    icon: "bg-muted-foreground text-background",
    link: "hover:text-foreground",
    store: "border-border bg-secondary text-foreground hover:bg-muted",
  },
};

export function EcosystemGrid() {
  return (
    <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
      {platforms.map((p) => {
        const styles = accentStyles[p.accent];
        const Icon = p.icon;
        return (
          <Card
            key={p.id}
            className="group overflow-hidden transition-all hover:-translate-y-1 hover:border-primary/30 hover:shadow-md"
          >
            <CardHeader className="flex flex-row items-start gap-4">
              <span className={cn("flex size-12 shrink-0 items-center justify-center rounded-xl", styles.icon)}>
                <Icon className="size-6" />
              </span>
              <div className="min-w-0 flex-1">
                <CardTitle className="text-base font-bold leading-snug">{p.name}</CardTitle>
                <CardDescription className="mt-1 text-xs leading-5">{p.tagline}</CardDescription>
              </div>
            </CardHeader>

            <CardContent className="flex flex-1 flex-col gap-4">
              <p className="text-sm leading-7 text-muted-foreground">{p.description}</p>

              <Link
                href={p.url}
                target="_blank"
                rel="noopener noreferrer"
                className={cn("inline-flex items-center gap-1.5 text-sm font-medium transition-colors", styles.link)}
              >
                زيارة المنصة
                <ExternalLink className="size-3.5" />
              </Link>

              <div className="mt-auto flex flex-wrap gap-2 pt-2">
                {p.apps.map((app, i) => (
                  <div key={i} className="flex w-full flex-wrap gap-2">
                    <StoreBadge variant="google" label={app.label} className={styles.store} disabled={!app.googlePlay} />
                    {app.appStore ? (
                      <StoreBadge variant="apple" label={app.label} className={styles.store} />
                    ) : null}
                  </div>
                ))}
              </div>
            </CardContent>
          </Card>
        );
      })}
    </div>
  );
}

function StoreBadge({
  variant,
  label,
  className,
  disabled,
}: {
  variant: "google" | "apple";
  label: string;
  className?: string;
  disabled?: boolean;
}) {
  const icon =
    variant === "google" ? (
      <svg viewBox="0 0 24 24" fill="currentColor" className="size-4">
        <path d="M3.609 1.814 13.792 12 3.61 22.186a.996.996 0 0 1-.61-.92V2.734a1 1 0 0 1 .609-.92Zm10.89 10.893 2.302 2.302-10.937 6.333 8.635-8.635Zm3.199-3.198 2.807 1.626a1 1 0 0 1 0 1.73l-2.808 1.626L14.8 12l2.898-2.491ZM5.864 2.658 16.8 8.99l-2.302 2.302-8.634-8.634Z" />
      </svg>
    ) : (
      <svg viewBox="0 0 24 24" fill="currentColor" className="size-4">
        <path d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.81-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11Z" />
      </svg>
    );

  if (disabled) {
    return (
      <Button
        size="sm"
        variant="outline"
        disabled
        className={cn("h-8 gap-1.5 border-dashed text-xs opacity-70", className)}
        title="سيتوفر قريباً"
      >
        {icon}
        {variant === "google" ? "Google Play" : "App Store"}
      </Button>
    );
  }

  return (
    <Button
      size="sm"
      variant="outline"
      className={cn("h-8 gap-1.5 text-xs", className)}
      render={<a href="#" aria-label={`${label} على ${variant === "google" ? "Google Play" : "App Store"}`} />}
    >
      {icon}
      {variant === "google" ? "Google Play" : "App Store"}
    </Button>
  );
}
