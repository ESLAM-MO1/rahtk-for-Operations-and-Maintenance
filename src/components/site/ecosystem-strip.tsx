"use client";

import { useEffect, useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { ExternalLink } from "lucide-react";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

export type EcosystemItem = {
  id: string;
  name: string;
  tagline: string;
  url: string;
  logo: string;
  apps: { label: string; googlePlay?: string; appStore?: string }[];
};

const items: EcosystemItem[] = [
  {
    id: "fatoora",
    name: "منصة فاتورة راحتك",
    tagline: "تسوق ومنتجات وخدمات بفاتورة واحدة",
    url: "https://rahtk.sa",
    logo: "/brand/logo-fatoora.png",
    apps: [{ label: "تطبيق فاتورة راحتك" }],
  },
  {
    id: "shipping",
    name: "منصة شحن راحتك",
    tagline: "حلول الشحن والتوصيل الذكية",
    url: "https://rahtk.net",
    logo: "/brand/logo-shipping.png",
    apps: [{ label: "تطبيق شحن راحتك" }],
  },
  {
    id: "injaza",
    name: "منصة إنجاز راحتك",
    tagline: "إدارة المشاريع والتشغيل",
    url: "https://injaza.com",
    logo: "/brand/logo-injaza.png",
    apps: [{ label: "تطبيق إنجاز راحتك" }],
  },
  {
    id: "mzadr",
    name: "منصة مزاد راحتك",
    tagline: "مزادات وفرص توريد شفافة",
    url: "https://mzadr.com",
    logo: "/brand/logo-mzadr.png",
    apps: [{ label: "تطبيق مزاد راحتك" }],
  },
  {
    id: "mithaq",
    name: "أكاديمية ميثاق",
    tagline: "تدريب وتأهيل فرق العمل",
    url: "https://mithaqd.com",
    logo: "/brand/logo.png",
    apps: [{ label: "تطبيق أكاديمية ميثاق" }],
  },
  {
    id: "orders",
    name: "تطبيق راحتك لطلبات",
    tagline: "تاجر / عميل / سائق",
    url: "#",
    logo: "/brand/logo.png",
    apps: [
      { label: "تطبيق التاجر" },
      { label: "تطبيق العميل" },
      { label: "تطبيق السائق" },
    ],
  },
  {
    id: "platforms",
    name: "تطبيق منصات راحتك",
    tagline: "كل المنصات من شاشة واحدة",
    url: "#",
    logo: "/brand/logo.png",
    apps: [{ label: "تطبيق منصات راحتك" }],
  },
];

export function EcosystemStrip() {
  const [index, setIndex] = useState(0);
  const [isPaused, setIsPaused] = useState(false);

  useEffect(() => {
    if (isPaused) return;
    const timer = setInterval(() => {
      setIndex((prev) => (prev + 1) % items.length);
    }, 4000);
    return () => clearInterval(timer);
  }, [isPaused]);

  const active = items[index];

  return (
    <section
      className="relative overflow-hidden border-y border-border bg-gradient-to-b from-secondary/60 to-secondary/30 py-10 sm:py-16"
      dir="rtl"
      onMouseEnter={() => setIsPaused(true)}
      onMouseLeave={() => setIsPaused(false)}
    >
      <div className="mx-auto max-w-7xl px-4">
        <div className="mb-8 text-center">
          <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">منظومة راحتك التجارية</p>
          <h2 className="mt-1 text-2xl font-bold sm:text-3xl">كل خدمات راحتك في منظومة واحدة</h2>
        </div>

        <div className="relative mx-auto max-w-4xl rounded-2xl border border-border bg-white p-6 shadow-sm sm:p-10">
          <div className="relative min-h-[220px] sm:min-h-[180px]">
            <AnimatePresence mode="wait">
              <motion.div
                key={active.id}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -20 }}
                transition={{ duration: 0.35, ease: "easeOut" }}
                className="flex flex-col items-center gap-6 sm:flex-row sm:items-start sm:gap-8"
              >
                <div className="relative flex size-28 shrink-0 items-center justify-center overflow-hidden rounded-2xl border border-border bg-white p-3 shadow-sm sm:size-36">
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={active.logo} alt={active.name} className="h-full w-full object-contain" />
                </div>

                <div className="flex-1 text-center sm:text-start">
                  <h3 className="text-2xl font-bold sm:text-3xl">{active.name}</h3>
                  <p className="mt-2 text-sm text-muted-foreground sm:text-base">{active.tagline}</p>

                  <div className="mt-4 flex flex-wrap items-center justify-center gap-2 sm:justify-start">
                    {active.url !== "#" ? (
                      <Button
                        size="sm"
                        variant="outline"
                        className="h-9 gap-1.5 border-primary/20 bg-white text-xs text-primary hover:bg-primary/5"
                        render={<a href={active.url} target="_blank" rel="noopener noreferrer" aria-label={`زيارة ${active.name}`} />}
                      >
                        زيارة المنصة
                        <ExternalLink className="size-3" />
                      </Button>
                    ) : null}

                    {active.apps.map((app, i) => (
                      <div key={i} className="flex gap-1.5">
                        <StoreBadge variant="google" label={app.label} />
                        <StoreBadge variant="apple" label={app.label} />
                      </div>
                    ))}
                  </div>
                </div>
              </motion.div>
            </AnimatePresence>
          </div>

          <div className="mt-8 flex flex-wrap items-center justify-center gap-2 border-t border-border pt-6 sm:gap-3">
            {items.map((item, i) => (
              <button
                key={item.id}
                onClick={() => setIndex(i)}
                className={cn(
                  "group relative flex size-11 items-center justify-center overflow-hidden rounded-xl border bg-white p-1.5 transition-all sm:size-14",
                  i === index
                    ? "border-primary shadow-md ring-2 ring-primary/20"
                    : "border-border opacity-70 grayscale hover:opacity-100 hover:grayscale-0"
                )}
                aria-label={item.name}
              >
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={item.logo} alt="" className="h-full w-full object-contain" />
                <span className="pointer-events-none absolute -top-9 left-1/2 z-10 hidden -translate-x-1/2 whitespace-nowrap rounded-md bg-foreground px-2 py-1 text-[10px] text-background opacity-0 transition-opacity group-hover:opacity-100 sm:block">
                  {item.name}
                </span>
              </button>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}

function StoreBadge({ variant, label }: { variant: "google" | "apple"; label: string }) {
  const icon =
    variant === "google" ? (
      <svg viewBox="0 0 24 24" fill="currentColor" className="size-3.5">
        <path d="M3.609 1.814 13.792 12 3.61 22.186a.996.996 0 0 1-.61-.92V2.734a1 1 0 0 1 .609-.92Zm10.89 10.893 2.302 2.302-10.937 6.333 8.635-8.635Zm3.199-3.198 2.807 1.626a1 1 0 0 1 0 1.73l-2.808 1.626L14.8 12l2.898-2.491ZM5.864 2.658 16.8 8.99l-2.302 2.302-8.634-8.634Z" />
      </svg>
    ) : (
      <svg viewBox="0 0 24 24" fill="currentColor" className="size-3.5">
        <path d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.81-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11Z" />
      </svg>
    );

  return (
    <Button
      size="sm"
      variant="outline"
      disabled
      className="h-9 gap-1.5 border-dashed border-border bg-muted/30 text-[10px] text-muted-foreground opacity-80"
      title={`${label} — سيتوفر قريباً`}
    >
      {icon}
      {variant === "google" ? "Google Play" : "App Store"}
    </Button>
  );
}
