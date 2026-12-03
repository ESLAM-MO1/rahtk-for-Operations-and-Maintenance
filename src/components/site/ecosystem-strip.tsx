"use client";

import { useEffect, useState, useCallback, useRef } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { ExternalLink, ChevronLeft, ChevronRight } from "lucide-react";
import { cn } from "@/lib/utils";

export type EcosystemItem = {
  id: string;
  name: string;
  tagline: string;
  url: string;
  logo: string;
  apps: { label: string }[];
  accent: string;
};

const items: EcosystemItem[] = [
  {
    id: "fatoora",
    name: "منصة فاتورة راحتك",
    tagline: "تسوق ومنتجات وخدمات بفاتورة واحدة",
    url: "https://rahtk.sa",
    logo: "/brand/logo-fatoora.png",
    apps: [{ label: "فاتورة راحتك" }],
    accent: "#1B5E3E",
  },
  {
    id: "shipping",
    name: "منصة شحن راحتك",
    tagline: "حلول الشحن والتوصيل الذكية",
    url: "https://rahtk.net",
    logo: "/brand/logo-shipping.png",
    apps: [{ label: "شحن راحتك" }],
    accent: "#1E4D8C",
  },
  {
    id: "injaza",
    name: "منصة إنجاز راحتك",
    tagline: "إدارة المشاريع والتشغيل",
    url: "https://injaza.com",
    logo: "/brand/logo-injaza.png",
    apps: [{ label: "إنجاز راحتك" }],
    accent: "#C4A96B",
  },
  {
    id: "mzadr",
    name: "منصة مزاد راحتك",
    tagline: "مزادات وفرص توريد شفافة",
    url: "https://mzadr.com",
    logo: "/brand/logo-mzadr.png",
    apps: [{ label: "مزاد راحتك" }],
    accent: "#0F4C5C",
  },
  {
    id: "mithaq",
    name: "أكاديمية ميثاق",
    tagline: "تدريب وتأهيل فرق العمل",
    url: "https://mithaqd.com",
    logo: "/brand/logo-clean.png",
    apps: [{ label: "أكاديمية ميثاق" }],
    accent: "#7C3AED",
  },
  {
    id: "orders",
    name: "تطبيق راحتك لطلبات",
    tagline: "تاجر / عميل / سائق",
    url: "#",
    logo: "/brand/logo-clean.png",
    apps: [{ label: "التاجر" }, { label: "العميل" }, { label: "السائق" }],
    accent: "#1B5E3E",
  },
  {
    id: "platforms",
    name: "تطبيق منصات راحتك",
    tagline: "كل المنصات من شاشة واحدة",
    url: "#",
    logo: "/brand/logo-clean.png",
    apps: [{ label: "منصات راحتك" }],
    accent: "#1E4D8C",
  },
];

const AUTO_INTERVAL = 5000;

export function EcosystemStrip() {
  const [index, setIndex] = useState(0);
  const [progress, setProgress] = useState(0);
  const [isPaused, setIsPaused] = useState(false);
  const rafRef = useRef<number | null>(null);
  const startRef = useRef<number>(0);

  const goNext = useCallback(() => {
    setIndex((prev) => (prev + 1) % items.length);
    setProgress(0);
    startRef.current = Date.now();
  }, []);

  const goPrev = useCallback(() => {
    setIndex((prev) => (prev - 1 + items.length) % items.length);
    setProgress(0);
    startRef.current = Date.now();
  }, []);

  const goTo = useCallback((i: number) => {
    setIndex(i);
    setProgress(0);
    startRef.current = Date.now();
  }, []);

  useEffect(() => {
    startRef.current = Date.now();
    const frame = () => {
      if (isPaused) {
        rafRef.current = requestAnimationFrame(frame);
        return;
      }
      const elapsed = Date.now() - startRef.current;
      const p = Math.min((elapsed / AUTO_INTERVAL) * 100, 100);
      setProgress(p);
      if (p >= 100) {
        goNext();
      } else {
        rafRef.current = requestAnimationFrame(frame);
      }
    };
    rafRef.current = requestAnimationFrame(frame);
    return () => {
      if (rafRef.current) cancelAnimationFrame(rafRef.current);
    };
  }, [index, isPaused, goNext]);

  const active = items[index];

  return (
    <section
      className="relative overflow-hidden bg-primary py-16 text-primary-foreground sm:py-24"
      dir="rtl"
      onMouseEnter={() => setIsPaused(true)}
      onMouseLeave={() => setIsPaused(false)}
    >
      {/* Background glows */}
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0"
        style={{
          background:
            "radial-gradient(circle at 15% 25%, rgba(255,255,255,0.12) 0%, transparent 35%), radial-gradient(circle at 85% 80%, rgba(0,0,0,0.25) 0%, transparent 40%)",
        }}
      />

      <div className="relative mx-auto max-w-6xl px-4">
        {/* Header */}
        <div className="mb-12 text-center sm:mb-16">
          <span className="inline-flex items-center gap-2 rounded-full border border-white/20 bg-white/10 px-4 py-1.5 text-xs font-medium backdrop-blur-sm">
            منظومة راحتك التجارية
          </span>
          <h2 className="mt-5 text-3xl font-bold leading-tight sm:text-4xl lg:text-5xl">
            كل خدمات راحتك في منظومة واحدة
          </h2>
          <p className="mx-auto mt-4 max-w-2xl text-base leading-7 text-primary-foreground/70">
            سبع منصات وتطبيقات مترابطة تخدم عملك من الفاتورة إلى الشحن، الإنجاز، المزاد، والتدريب.
          </p>
        </div>

        {/* Showcase card */}
        <div className="relative mx-auto max-w-4xl rounded-[2rem] border border-white/15 bg-white/10 p-1.5 shadow-2xl backdrop-blur-md">
          <div className="relative overflow-hidden rounded-[1.75rem] bg-gradient-to-br from-white via-white to-secondary/70 p-7 text-foreground shadow-inner sm:p-12">
            {/* Progress bar */}
            <div className="absolute inset-x-0 top-0 h-1.5 bg-border/40">
              <motion.div
                className="h-full bg-primary"
                style={{ width: `${progress}%` }}
                transition={{ duration: 0 }}
              />
            </div>

            <div className="relative min-h-[320px] sm:min-h-[260px]">
              <AnimatePresence mode="wait">
                <motion.div
                  key={active.id}
                  initial={{ opacity: 0, scale: 0.96, y: 24 }}
                  animate={{ opacity: 1, scale: 1, y: 0 }}
                  exit={{ opacity: 0, scale: 1.01, y: -24 }}
                  transition={{ duration: 0.45, ease: [0.22, 1, 0.36, 1] }}
                  className="flex flex-col items-center gap-8 sm:flex-row sm:items-center sm:gap-12"
                >
                  {/* Logo with colored glow */}
                  <div className="relative shrink-0">
                    <div
                      className="absolute -inset-6 rounded-full blur-3xl"
                      style={{ backgroundColor: active.accent, opacity: 0.2 }}
                    />
                    <div className="relative flex size-40 items-center justify-center overflow-hidden rounded-2xl bg-white p-5 shadow-xl ring-1 ring-black/5 sm:size-48">
                      {/* eslint-disable-next-line @next/next/no-img-element */}
                      <img
                        src={active.logo}
                        alt={active.name}
                        className="h-full w-full object-contain drop-shadow-sm"
                      />
                    </div>
                  </div>

                  {/* Content */}
                  <div className="flex-1 text-center sm:text-start">
                    <span
                      className="inline-block rounded-md px-2.5 py-1 text-[10px] font-semibold uppercase tracking-wider text-white"
                      style={{ backgroundColor: active.accent }}
                    >
                      {active.url === "#" ? "قريباً" : "متاح الآن"}
                    </span>
                    <h3 className="mt-3 text-2xl font-bold tracking-tight text-foreground sm:text-3xl lg:text-4xl">
                      {active.name}
                    </h3>
                    <p className="mt-2 text-base text-muted-foreground sm:text-lg">{active.tagline}</p>

                    <div className="mt-7 flex flex-wrap items-center justify-center gap-3 sm:justify-start">
                      {active.url !== "#" ? (
                        <a
                          href={active.url}
                          target="_blank"
                          rel="noopener noreferrer"
                          className="inline-flex h-12 items-center gap-2 rounded-xl bg-primary px-6 text-sm font-semibold text-primary-foreground shadow-lg shadow-primary/25 transition-transform hover:scale-[1.03] active:scale-[0.98]"
                        >
                          زيارة المنصة
                          <ExternalLink className="size-4" />
                        </a>
                      ) : null}

                      {active.apps.map((app, i) => (
                        <div key={i} className="flex gap-2">
                          <StoreBadge variant="google" label={app.label} />
                          <StoreBadge variant="apple" label={app.label} />
                        </div>
                      ))}
                    </div>
                  </div>
                </motion.div>
              </AnimatePresence>
            </div>

            {/* Arrows */}
            <button
              onClick={goPrev}
              className="absolute right-4 top-1/2 hidden size-11 -translate-y-1/2 items-center justify-center rounded-full border border-border bg-white text-foreground shadow-md transition-all hover:bg-secondary hover:shadow-lg sm:flex"
              aria-label="السابق"
            >
              <ChevronRight className="size-5" />
            </button>
            <button
              onClick={goNext}
              className="absolute left-4 top-1/2 hidden size-11 -translate-y-1/2 items-center justify-center rounded-full border border-border bg-white text-foreground shadow-md transition-all hover:bg-secondary hover:shadow-lg sm:flex"
              aria-label="التالي"
            >
              <ChevronLeft className="size-5" />
            </button>
          </div>
        </div>

        {/* Thumbnails */}
        <div className="mt-10 flex flex-wrap items-start justify-center gap-3 sm:gap-4">
          {items.map((item, i) => (
            <button
              key={item.id}
              onClick={() => goTo(i)}
              className={cn(
                "group flex flex-col items-center gap-2 transition-all",
                i === index ? "opacity-100" : "opacity-55 hover:opacity-90"
              )}
            >
              <span
                  className={cn(
                  "flex size-14 items-center justify-center overflow-hidden rounded-xl border bg-white p-2 shadow-sm transition-all sm:size-16",
                  i === index
                    ? "border-primary ring-2 ring-primary/30 scale-110"
                    : "border-white/40 hover:border-primary/50"
                )}
              >
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={item.logo} alt="" className="h-full w-full object-contain" />
              </span>
              <span
                className={cn(
                  "max-w-[72px] text-center text-[10px] font-medium leading-tight transition-colors sm:max-w-[84px] sm:text-[11px]",
                  i === index ? "text-white" : "text-primary-foreground/55"
                )}
              >
                {item.name.replace("منصة ", "").replace("تطبيق ", "")}
              </span>
            </button>
          ))}
        </div>
      </div>
    </section>
  );
}

function StoreBadge({ variant, label }: { variant: "google" | "apple"; label: string }) {
  return (
    <span className="group relative inline-flex cursor-default items-center gap-2 overflow-hidden rounded-lg bg-[#1a1a1a] px-3 py-2.5 text-white shadow-md transition-transform hover:scale-[1.03]">
      {variant === "google" ? (
        <svg viewBox="0 0 24 24" fill="currentColor" className="size-6 shrink-0">
          <path d="M3.609 1.814 13.792 12 3.61 22.186a.996.996 0 0 1-.61-.92V2.734a1 1 0 0 1 .609-.92Zm10.89 10.893 2.302 2.302-10.937 6.333 8.635-8.635Zm3.199-3.198 2.807 1.626a1 1 0 0 1 0 1.73l-2.808 1.626L14.8 12l2.898-2.491ZM5.864 2.658 16.8 8.99l-2.302 2.302-8.634-8.634Z" />
        </svg>
      ) : (
        <svg viewBox="0 0 24 24" fill="currentColor" className="size-6 shrink-0">
          <path d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.81-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11Z" />
        </svg>
      )}
      <span className="flex flex-col items-start leading-none">
        <span className="text-[8px] uppercase tracking-wide opacity-80">
          {variant === "google" ? "Get it on" : "Download on the"}
        </span>
        <span className="text-sm font-semibold">{variant === "google" ? "Google Play" : "App Store"}</span>
      </span>
      <span className="absolute right-0 top-0 rounded-bl-md bg-primary px-1.5 py-0.5 text-[8px] font-bold text-primary-foreground">
        قريباً
      </span>
    </span>
  );
}
