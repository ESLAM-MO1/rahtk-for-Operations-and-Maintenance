"use client";

import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { ArrowUpLeft, ChevronDown, ChevronUp, X } from "lucide-react";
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
    id: "injaza",
    name: "منصة إنجاز راحتك",
    tagline: "إدارة المشاريع والتشغيل",
    url: "https://injaza.com",
    logo: "/brand/logo-injaza.png",
    apps: [{ label: "إنجاز راحتك" }],
    accent: "#B08B3E",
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
    id: "platforms",
    name: "تطبيق منصات راحتك",
    tagline: "كل المنصات من شاشة واحدة",
    url: "#",
    logo: "/brand/logo-fatoora.png",
    apps: [{ label: "منصات راحتك" }],
    accent: "#3B5BA9",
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
    id: "maintenance",
    name: "منصة راحتك للتشغيل والصيانة",
    tagline: "تشغيل وصيانة ونظافة بمعايير ثابتة وجودة مضبوطة",
    url: "https://rahatk.sa",
    logo: "/brand/logo.png",
    apps: [],
    accent: "#2E7D5B",
  },
  {
    id: "academy",
    name: "منصة اكاديمية راحتك",
    tagline: "تدريب وتأهيل فرق العمل",
    url: "https://mithaqd.com",
    logo: "/brand/logo-academy.png",
    apps: [{ label: "أكاديمية راحتك" }],
    accent: "#C9A227",
  },
];

/**
 * Vertical side rail with the ecosystem's platform icons.
 * Hovering / tapping an icon opens a floating card next to the rail.
 */
export function EcosystemStrip() {
  const [hovered, setHovered] = useState<number | null>(null);
  const [pinned, setPinned] = useState<number | null>(null);

  const open = hovered ?? pinned;
  const active = open !== null ? items[open] : null;

  const move = (dir: number) => {
    const base = open ?? 0;
    setPinned((base + dir + items.length) % items.length);
    setHovered(null);
  };

  return (
    <div
      dir="rtl"
      className="fixed left-2 top-1/2 z-40 -translate-y-1/2 sm:left-4"
      onMouseLeave={() => setHovered(null)}
    >
      <div className="relative flex flex-col items-center gap-1.5">
        {/* up arrow */}
        <button
          onClick={() => move(-1)}
          aria-label="المنصة السابقة"
          className="flex size-7 items-center justify-center rounded-full border border-black/5 bg-white text-[#1B5E3E] shadow-md transition hover:bg-[#F7F4ED]"
        >
          <ChevronUp className="size-4" />
        </button>

        {/* icon rail */}
        <div className="flex flex-col items-center gap-1.5 rounded-full border border-black/5 bg-white/95 px-1.5 py-2 shadow-[0_10px_30px_rgba(0,0,0,0.18)] backdrop-blur">
          {items.map((item, i) => (
            <button
              key={item.id}
              onMouseEnter={() => setHovered(i)}
              onFocus={() => setHovered(i)}
              onClick={() => setPinned(pinned === i ? null : i)}
              aria-label={item.name}
              title={item.name}
              className={cn(
                "relative flex size-9 shrink-0 items-center justify-center rounded-full transition-all duration-300 sm:size-10",
                open === i ? "scale-110" : "opacity-70 hover:opacity-100"
              )}
              style={
                open === i
                  ? { backgroundColor: `${item.accent}1A`, boxShadow: `inset 0 0 0 2px ${item.accent}` }
                  : undefined
              }
            >
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src={item.logo} alt="" className="size-7 object-contain sm:size-8" />
            </button>
          ))}
        </div>

        {/* down arrow */}
        <button
          onClick={() => move(1)}
          aria-label="المنصة التالية"
          className="flex size-7 items-center justify-center rounded-full border border-black/5 bg-white text-[#1B5E3E] shadow-md transition hover:bg-[#F7F4ED]"
        >
          <ChevronDown className="size-4" />
        </button>

        {/* الملف التعريفي — أيقونة PDF صغيرة */}
        <div className="group relative mt-1 flex justify-center">
          <a
            href="/rahtk-profile.pdf"
            target="_blank"
            rel="noopener noreferrer"
            aria-label="الملف التعريفي"
            title="الملف التعريفي"
            className="flex size-9 items-center justify-center rounded-full border border-[#C9A227]/40 bg-[#1B5E3E] shadow-md transition duration-300 hover:scale-110 hover:border-[#C9A227]"
          >
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src="/brand/profile-icon.svg" alt="" className="size-6 object-contain" />
          </a>
          <div className="pointer-events-none absolute left-full top-1/2 ml-3 w-[216px] -translate-y-1/2 -translate-x-1 rounded-xl border border-black/5 bg-white p-3 opacity-0 shadow-[0_12px_36px_rgba(0,0,0,0.22)] transition-all duration-200 group-hover:pointer-events-auto group-hover:translate-x-0 group-hover:opacity-100">
            <p className="text-xs font-bold text-[#1B5E3E]">الملف التعريفي</p>
            <p className="mt-1 text-[10px] leading-4 text-black/55">منظومة راحتك لخدمات الأعمال — PDF</p>
            <div className="mt-2 flex gap-1.5">
              <a
                href="/rahtk-profile.pdf"
                target="_blank"
                rel="noopener noreferrer"
                className="flex-1 rounded-md bg-[#1B5E3E] px-2 py-1.5 text-center text-[10px] font-semibold text-white"
              >
                فتح الملف
              </a>
              <a
                href="/rahtk-profile.pdf"
                download="rahtk-profile.pdf"
                className="flex-1 rounded-md border border-[#1B5E3E]/20 px-2 py-1.5 text-center text-[10px] font-semibold text-[#1B5E3E]"
              >
                تنزيل PDF
              </a>
            </div>
          </div>
        </div>

        {/* small green pointer, like the reference image */}
        <AnimatePresence>
          {active ? (
            <motion.span
              key="pointer"
              initial={{ opacity: 0, x: -6 }}
              animate={{ opacity: 1, x: 0 }}
              exit={{ opacity: 0, x: -6 }}
              className="absolute left-full top-1/2 -z-10 -translate-y-1/2 text-[#1B5E3E]"
              aria-hidden
            >
              <svg width="12" height="20" viewBox="0 0 12 20" fill="currentColor">
                <path d="M12 10 0 0v20L12 10Z" />
              </svg>
            </motion.span>
          ) : null}
        </AnimatePresence>

        {/* floating card */}
        <AnimatePresence mode="wait">
          {active && open !== null ? (
            <motion.div
              key={active.id}
              initial={{ opacity: 0, x: -14, scale: 0.96 }}
              animate={{ opacity: 1, x: 0, scale: 1 }}
              exit={{ opacity: 0, x: -10, scale: 0.98 }}
              transition={{ duration: 0.22, ease: [0.22, 1, 0.36, 1] }}
              className="absolute left-full top-1/2 ml-3 w-[220px] -translate-y-1/2 rounded-2xl border border-black/5 bg-white p-4 text-right shadow-[0_20px_60px_rgba(0,0,0,0.28)] sm:ml-4 sm:w-[286px]"
              onMouseEnter={() => setHovered(open)}
            >
              <button
                onClick={() => {
                  setHovered(null);
                  setPinned(null);
                }}
                aria-label="إغلاق"
                className="absolute left-2 top-2 flex size-6 items-center justify-center rounded-full text-black/35 transition hover:bg-black/5 hover:text-black/70"
              >
                <X className="size-3.5" />
              </button>

              <div className="flex items-center gap-3">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={active.logo} alt={active.name} className="size-12 shrink-0 object-contain" />
                <div className="min-w-0 flex-1">
                  <h4 className="truncate text-sm font-bold text-[#1B5E3E]">{active.name}</h4>
                  <span
                    className="mt-0.5 inline-block rounded-full px-2 py-0.5 text-[9px] font-semibold"
                    style={{ backgroundColor: `${active.accent}18`, color: active.accent }}
                  >
                    {active.url === "#" ? "قريباً" : "متاح الآن"}
                  </span>
                </div>
              </div>

              <p className="mt-3 text-[11px] leading-5 text-black/55">{active.tagline}</p>

              <div className="mt-3 flex flex-wrap gap-1.5">
                {active.apps.map((app, i) => (
                  <div key={i} className="flex gap-1.5">
                    <StoreBadge variant="google" label={app.label} accent={active.accent} />
                    <StoreBadge variant="apple" label={app.label} accent={active.accent} />
                  </div>
                ))}
              </div>

              {active.url !== "#" ? (
                <a
                  href={active.url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="mt-3 flex h-9 items-center justify-center gap-2 rounded-lg bg-[#1B5E3E] text-xs font-semibold text-white transition hover:bg-[#164c32]"
                >
                  زيارة الموقع
                  <ArrowUpLeft className="size-3.5" />
                </a>
              ) : (
                <div className="mt-3 flex h-9 items-center justify-center rounded-lg bg-black/[0.04] text-[11px] font-medium text-black/40">
                  الروابط قريباً
                </div>
              )}
            </motion.div>
          ) : null}
        </AnimatePresence>
      </div>
    </div>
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
      className="relative inline-flex h-8 items-center gap-1.5 overflow-hidden rounded-md bg-[#111] px-2 text-white"
      title={`${label} — سيتوفر قريباً`}
    >
      {variant === "google" ? (
        <svg viewBox="0 0 24 24" fill="currentColor" className="size-3.5 shrink-0">
          <path d="M3.609 1.814 13.792 12 3.61 22.186a.996.996 0 0 1-.61-.92V2.734a1 1 0 0 1 .609-.92Zm10.89 10.893 2.302 2.302-10.937 6.333 8.635-8.635Zm3.199-3.198 2.807 1.626a1 1 0 0 1 0 1.73l-2.808 1.626L14.8 12l2.898-2.491ZM5.864 2.658 16.8 8.99l-2.302 2.302-8.634-8.634Z" />
        </svg>
      ) : (
        <svg viewBox="0 0 24 24" fill="currentColor" className="size-3.5 shrink-0">
          <path d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.81-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11Z" />
        </svg>
      )}
      <span className="flex flex-col items-start leading-none">
        <span className="text-[6px] uppercase tracking-wide text-white/50">
          {variant === "google" ? "Get it on" : "Download on"}
        </span>
        <span className="text-[9px] font-semibold">{variant === "google" ? "Google Play" : "App Store"}</span>
      </span>
      <span
        className="absolute left-0 top-0 rounded-br px-1 py-0.5 text-[6px] font-bold text-white"
        style={{ backgroundColor: accent }}
      >
        قريباً
      </span>
    </span>
  );
}
