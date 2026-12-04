"use client";

import { useEffect, useState, useCallback, useRef } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { ArrowUpLeft, ChevronLeft, ChevronRight, Sparkles } from "lucide-react";
import { cn } from "@/lib/utils";

export type EcosystemItem = {
  id: string;
  name: string;
  short: string;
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
    short: "فاتورة راحتك",
    tagline: "تسوق ومنتجات وخدمات بفاتورة واحدة",
    url: "https://rahtk.sa",
    logo: "/brand/logo-fatoora.png",
    apps: [{ label: "فاتورة راحتك" }],
    accent: "#37D39B",
  },
  {
    id: "shipping",
    name: "منصة شحن راحتك",
    short: "شحن راحتك",
    tagline: "حلول الشحن والتوصيل الذكية",
    url: "https://rahtk.net",
    logo: "/brand/logo-shipping.png",
    apps: [{ label: "شحن راحتك" }],
    accent: "#63B3FF",
  },
  {
    id: "injaza",
    name: "منصة إنجاز راحتك",
    short: "إنجاز راحتك",
    tagline: "إدارة المشاريع والتشغيل",
    url: "https://injaza.com",
    logo: "/brand/logo-injaza.png",
    apps: [{ label: "إنجاز راحتك" }],
    accent: "#E3BE72",
  },
  {
    id: "mzadr",
    name: "منصة مزاد راحتك",
    short: "مزاد راحتك",
    tagline: "مزادات وفرص توريد شفافة",
    url: "https://mzadr.com",
    logo: "/brand/logo-mzadr.png",
    apps: [{ label: "مزاد راحتك" }],
    accent: "#4FD1C5",
  },
  {
    id: "academy",
    name: "أكاديمية راحتك",
    short: "أكاديمية راحتك",
    tagline: "تدريب وتأهيل فرق العمل",
    url: "https://mithaqd.com",
    logo: "/brand/logo-academy.png",
    apps: [{ label: "أكاديمية راحتك" }],
    accent: "#F2C14E",
  },
  {
    id: "orders",
    name: "تطبيق راحتك لطلبات",
    short: "راحتك لطلبات",
    tagline: "تاجر / عميل / سائق",
    url: "#",
    logo: "/brand/logo-clean.png",
    apps: [{ label: "التاجر" }, { label: "العميل" }, { label: "السائق" }],
    accent: "#8BE28B",
  },
  {
    id: "platforms",
    name: "تطبيق منصات راحتك",
    short: "منصات راحتك",
    tagline: "كل المنصات من شاشة واحدة",
    url: "#",
    logo: "/brand/logo-clean.png",
    apps: [{ label: "منصات راحتك" }],
    accent: "#A5B4FC",
  },
];

const AUTO_INTERVAL = 5500;
const RING = 2 * Math.PI * 47;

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
      if (p >= 100) goNext();
      else rafRef.current = requestAnimationFrame(frame);
    };
    rafRef.current = requestAnimationFrame(frame);
    return () => {
      if (rafRef.current) cancelAnimationFrame(rafRef.current);
    };
  }, [index, isPaused, goNext]);

  const active = items[index];
  const number = String(index + 1).padStart(2, "0");
  const total = String(items.length).padStart(2, "0");

  return (
    <section
      dir="rtl"
      className="relative isolate overflow-hidden bg-[#06251C] py-16 text-white sm:py-24"
      onMouseEnter={() => setIsPaused(true)}
      onMouseLeave={() => setIsPaused(false)}
    >
      {/* ambient layers */}
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 -z-10"
        style={{
          background:
            "radial-gradient(60% 60% at 80% 15%, rgba(55,211,155,0.16), transparent 70%), radial-gradient(50% 50% at 10% 90%, rgba(99,179,255,0.10), transparent 70%), linear-gradient(160deg,#06251C 0%,#073426 45%,#052019 100%)",
        }}
      />
      <div
        aria-hidden
        className="pointer-events-none absolute inset-0 -z-10 opacity-[0.16]"
        style={{
          backgroundImage:
            "linear-gradient(rgba(255,255,255,.12) 1px,transparent 1px),linear-gradient(90deg,rgba(255,255,255,.12) 1px,transparent 1px)",
          backgroundSize: "56px 56px",
          maskImage: "linear-gradient(to bottom,transparent,#000 25%,#000 75%,transparent)",
        }}
      />
      <div
        aria-hidden
        className="pointer-events-none absolute -right-40 -top-40 -z-10 size-[36rem] rounded-full opacity-20 blur-3xl transition-colors duration-700"
        style={{ backgroundColor: active.accent }}
      />

      <div className="mx-auto max-w-7xl px-4 sm:px-6">
        {/* ---------- editorial header ---------- */}
        <div className="mb-10 flex flex-col items-start justify-between gap-6 sm:mb-14 lg:flex-row lg:items-end">
          <div className="max-w-2xl">
            <div className="inline-flex items-center gap-2 rounded-full border border-white/15 bg-white/[0.06] px-3.5 py-1.5 text-[11px] font-medium tracking-wide text-white/80 backdrop-blur">
              <Sparkles className="size-3.5" style={{ color: active.accent }} />
              منظومة راحتك التجارية
              <span className="mx-1 h-3 w-px bg-white/20" />
              <span className="text-white/50">Ecosystem</span>
            </div>
            <h2 className="mt-5 text-3xl font-bold leading-[1.25] tracking-tight sm:text-4xl lg:text-[3.1rem]">
              سبع منصات،{" "}
              <span
                className="bg-clip-text text-transparent"
                style={{ backgroundImage: `linear-gradient(90deg, ${active.accent}, #ffffff)` }}
              >
                منظومة واحدة
              </span>
            </h2>
            <p className="mt-3 max-w-xl text-sm leading-7 text-white/55 sm:text-base">
              من الفاتورة إلى الشحن والإنجاز والمزاد والتدريب — كل خدمات راحتك مترابطة في تجربة واحدة.
            </p>
          </div>

          <div className="flex items-end gap-4 border-r-2 border-white/15 pr-5">
            <div className="text-6xl font-light leading-none tracking-tighter text-white/90 sm:text-7xl">
              {total}
            </div>
            <div className="pb-2 text-xs leading-5 text-white/50">
              منصة وتطبيق
              <br />
              في منظومة واحدة
            </div>
          </div>
        </div>

        {/* ---------- main composition ---------- */}
        <div className="grid items-stretch gap-5 lg:grid-cols-[1.05fr_0.95fr] lg:gap-7">
          {/* STAGE: no card, no white, logo floating inside an orbit */}
          <div className="relative flex min-h-[380px] items-center justify-center overflow-hidden rounded-[2rem] border border-white/10 bg-white/[0.035] backdrop-blur-sm sm:min-h-[440px]">
            {/* corner ticks */}
            <span className="absolute right-6 top-6 h-8 w-8 rounded-tr-lg border-r border-t border-white/20" />
            <span className="absolute bottom-6 left-6 h-8 w-8 rounded-bl-lg border-b border-l border-white/20" />

            {/* rotating dashed orbit */}
            <div aria-hidden className="pointer-events-none absolute inset-0 flex items-center justify-center">
              <motion.div
                className="aspect-square w-[82%] rounded-full border border-dashed border-white/15"
                animate={{ rotate: 360 }}
                transition={{ duration: 70, repeat: Infinity, ease: "linear" }}
              />
            </div>
            <div
              aria-hidden
              className="pointer-events-none absolute left-1/2 top-1/2 aspect-square w-[62%] -translate-x-1/2 -translate-y-1/2 rounded-full border border-white/[0.07]"
            />

            {/* progress ring */}
            <svg
              aria-hidden
              viewBox="0 0 100 100"
              className="pointer-events-none absolute left-1/2 top-1/2 aspect-square w-[91%] -translate-x-1/2 -translate-y-1/2 -rotate-90"
            >
              <circle cx="50" cy="50" r="47" fill="none" stroke="rgba(255,255,255,0.09)" strokeWidth="0.5" />
              <circle
                cx="50"
                cy="50"
                r="47"
                fill="none"
                stroke={active.accent}
                strokeWidth="0.85"
                strokeLinecap="round"
                strokeDasharray={`${(progress / 100) * RING} ${RING}`}
              />
            </svg>

            {/* accent glow behind logo */}
            <div
              aria-hidden
              className="pointer-events-none absolute left-1/2 top-1/2 aspect-square w-[48%] -translate-x-1/2 -translate-y-1/2 rounded-full opacity-25 blur-[70px] transition-colors duration-700"
              style={{ backgroundColor: active.accent }}
            />

            {/* floating logo — transparent, no frame, no white box */}
            <AnimatePresence mode="wait">
              <motion.div
                key={active.id}
                initial={{ opacity: 0, scale: 0.86, rotate: -6 }}
                animate={{ opacity: 1, scale: 1, rotate: 0 }}
                exit={{ opacity: 0, scale: 1.08, rotate: 5 }}
                transition={{ duration: 0.55, ease: [0.22, 1, 0.36, 1] }}
                className="relative z-10 flex w-[52%] max-w-[260px] items-center justify-center sm:w-[48%]"
              >
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img
                  src={active.logo}
                  alt={active.name}
                  className="h-auto w-full object-contain"
                  style={{ filter: "drop-shadow(0 18px 36px rgba(0,0,0,0.45))" }}
                />
              </motion.div>
            </AnimatePresence>

            {/* index + status */}
            <div className="absolute bottom-5 right-6 flex items-baseline gap-1.5 font-mono text-xs text-white/40">
              <span className="text-2xl font-light text-white/85">{number}</span>
              <span>/ {total}</span>
            </div>
            <div
              className="absolute left-6 top-6 inline-flex items-center gap-1.5 rounded-full border px-3 py-1 text-[10px] font-semibold backdrop-blur"
              style={{
                borderColor: `${active.accent}55`,
                backgroundColor: `${active.accent}1A`,
                color: active.accent,
              }}
            >
              <span className="size-1.5 rounded-full" style={{ backgroundColor: active.accent }} />
              {active.url === "#" ? "قريباً" : "متاح الآن"}
            </div>
          </div>

          {/* CONTENT column */}
          <div className="relative flex flex-col justify-center overflow-hidden rounded-[2rem] border border-white/10 bg-white/[0.035] px-6 py-8 backdrop-blur-sm sm:px-9 sm:py-10">
            <div
              aria-hidden
              className="absolute inset-x-0 top-0 h-px"
              style={{ background: `linear-gradient(90deg,transparent,${active.accent},transparent)` }}
            />
            <AnimatePresence mode="wait">
              <motion.div
                key={active.id}
                initial={{ opacity: 0, y: 22 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -18 }}
                transition={{ duration: 0.42, ease: [0.22, 1, 0.36, 1] }}
              >
                <div className="flex items-center gap-3 text-[11px] font-medium tracking-wide text-white/45">
                  <span className="h-px w-8" style={{ backgroundColor: active.accent }} />
                  المنصة رقم {number}
                </div>

                <h3 className="mt-4 text-3xl font-bold leading-tight tracking-tight sm:text-4xl lg:text-[2.7rem]">
                  {active.name}
                </h3>
                <p className="mt-3 text-sm leading-7 text-white/55 sm:text-base">{active.tagline}</p>

                <div className="my-7 h-px w-full bg-gradient-to-l from-white/15 via-white/5 to-transparent" />

                <div className="text-[11px] font-medium text-white/40">تطبيقات المنصة</div>
                <div className="mt-3 flex flex-wrap gap-2">
                  {active.apps.map((app, i) => (
                    <div key={i} className="flex gap-2">
                      <StoreBadge variant="google" label={app.label} accent={active.accent} />
                      <StoreBadge variant="apple" label={app.label} accent={active.accent} />
                    </div>
                  ))}
                </div>

                <div className="mt-8 flex flex-wrap items-center gap-3">
                  {active.url !== "#" ? (
                    <a
                      href={active.url}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="group inline-flex h-12 items-center gap-2.5 rounded-xl px-6 text-sm font-semibold text-[#06251C] shadow-lg transition-transform hover:scale-[1.03] active:scale-[0.98]"
                      style={{ backgroundColor: active.accent }}
                    >
                      زيارة المنصة
                      <ArrowUpLeft className="size-4 transition-transform group-hover:-translate-y-0.5 group-hover:translate-x-0.5" />
                    </a>
                  ) : null}

                  <div className="flex items-center gap-2">
                    <button
                      onClick={goPrev}
                      aria-label="السابق"
                      className="flex size-11 items-center justify-center rounded-xl border border-white/15 bg-white/[0.05] text-white/80 transition-colors hover:border-white/40 hover:bg-white/10"
                    >
                      <ChevronRight className="size-5" />
                    </button>
                    <button
                      onClick={goNext}
                      aria-label="التالي"
                      className="flex size-11 items-center justify-center rounded-xl border border-white/15 bg-white/[0.05] text-white/80 transition-colors hover:border-white/40 hover:bg-white/10"
                    >
                      <ChevronLeft className="size-5" />
                    </button>
                  </div>
                </div>
              </motion.div>
            </AnimatePresence>
          </div>
        </div>

        {/* ---------- platform rail: numbered chips, no white boxes ---------- */}
        <div className="mt-6 flex gap-2 overflow-x-auto pb-2 [scrollbar-width:none] [&::-webkit-scrollbar]:hidden">
          {items.map((item, i) => (
            <button
              key={item.id}
              onClick={() => goTo(i)}
              className={cn(
                "group relative flex min-w-[132px] flex-1 items-center gap-2.5 rounded-xl border px-3.5 py-3 text-right transition-all duration-300",
                i === index
                  ? "border-white/25 bg-white/[0.09]"
                  : "border-white/[0.07] bg-white/[0.02] hover:border-white/20 hover:bg-white/[0.06]"
              )}
            >
              <span
                className={cn(
                  "font-mono text-[10px] transition-colors",
                  i === index ? "" : "text-white/30"
                )}
                style={i === index ? { color: item.accent } : undefined}
              >
                {String(i + 1).padStart(2, "0")}
              </span>
              <span
                className={cn(
                  "flex-1 whitespace-nowrap text-[11px] font-medium transition-colors sm:text-xs",
                  i === index ? "text-white" : "text-white/50 group-hover:text-white/80"
                )}
              >
                {item.short}
              </span>
              <span
                className="size-1.5 shrink-0 rounded-full transition-opacity"
                style={{ backgroundColor: item.accent, opacity: i === index ? 1 : 0.25 }}
              />
              {i === index ? (
                <motion.span
                  layoutId="eco-active"
                  className="absolute inset-x-3 bottom-0 h-0.5 rounded-full"
                  style={{ backgroundColor: item.accent }}
                />
              ) : null}
            </button>
          ))}
        </div>
      </div>
    </section>
  );
}

function StoreBadge({
  variant,
  label,
  accent,
}: {
  variant: "google" | "apple";
  label: string;
  accent: string;
}) {
  return (
    <span
      className="relative inline-flex h-10 cursor-default items-center gap-2 overflow-hidden rounded-lg border border-white/10 bg-[#0B1712] px-2.5 text-white shadow-sm"
      title={`${label} — سيتوفر قريباً`}
    >
      {variant === "google" ? (
        <svg viewBox="0 0 24 24" fill="currentColor" className="size-4 shrink-0 text-white/90">
          <path d="M3.609 1.814 13.792 12 3.61 22.186a.996.996 0 0 1-.61-.92V2.734a1 1 0 0 1 .609-.92Zm10.89 10.893 2.302 2.302-10.937 6.333 8.635-8.635Zm3.199-3.198 2.807 1.626a1 1 0 0 1 0 1.73l-2.808 1.626L14.8 12l2.898-2.491ZM5.864 2.658 16.8 8.99l-2.302 2.302-8.634-8.634Z" />
        </svg>
      ) : (
        <svg viewBox="0 0 24 24" fill="currentColor" className="size-4 shrink-0 text-white/90">
          <path d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.81-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11Z" />
        </svg>
      )}
      <span className="flex flex-col items-start leading-none">
        <span className="text-[7px] uppercase tracking-wide text-white/45">
          {variant === "google" ? "Get it on" : "Download on"}
        </span>
        <span className="text-[11px] font-semibold">{variant === "google" ? "Google Play" : "App Store"}</span>
      </span>
      <span
        className="absolute left-0 top-0 rounded-br-md px-1.5 py-0.5 text-[7px] font-bold text-[#06251C]"
        style={{ backgroundColor: accent }}
      >
        قريباً
      </span>
    </span>
  );
}
