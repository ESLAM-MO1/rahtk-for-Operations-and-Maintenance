"use client";

import { useEffect, useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import Link from "next/link";
import { ExternalLink } from "lucide-react";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

export type EcosystemItem = {
  id: string;
  name: string;
  tagline: string;
  url: string;
  logo: string;
};

const items: EcosystemItem[] = [
  { id: "fatoora", name: "فاتورة راحتك", tagline: "تسوق ومنتجات وخدمات بفاتورة واحدة", url: "https://rahtk.sa", logo: "/brand/logo-fatoora.png" },
  { id: "shipping", name: "شحن راحتك", tagline: "حلول الشحن والتوصيل الذكية", url: "https://rahtk.net", logo: "/brand/logo-shipping.png" },
  { id: "injaza", name: "إنجاز راحتك", tagline: "إدارة المشاريع والتشغيل", url: "https://injaza.com", logo: "/brand/logo-injaza.png" },
  { id: "mzadr", name: "مزاد راحتك", tagline: "مزادات وفرص توريد شفافة", url: "https://mzadr.com", logo: "/brand/logo-mzadr.png" },
  { id: "mithaq", name: "أكاديمية ميثاق", tagline: "تدريب وتأهيل فرق العمل", url: "https://mithaqd.com", logo: "/brand/logo.png" },
  { id: "orders", name: "تطبيق راحتك لطلبات", tagline: "تاجر / عميل / سائق", url: "#", logo: "/brand/logo.png" },
  { id: "platforms", name: "تطبيق منصات راحتك", tagline: "كل المنصات من شاشة واحدة", url: "#", logo: "/brand/logo.png" },
];

export function EcosystemStrip() {
  const [index, setIndex] = useState(0);

  useEffect(() => {
    const timer = setInterval(() => {
      setIndex((prev) => (prev + 1) % items.length);
    }, 3500);
    return () => clearInterval(timer);
  }, []);

  return (
    <section className="relative overflow-hidden border-y border-border bg-secondary/40 py-10 sm:py-14" dir="rtl">
      <div className="mx-auto max-w-7xl px-4">
        <div className="mb-6 flex flex-wrap items-end justify-between gap-3">
          <div>
            <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">منظومة راحتك التجارية</p>
            <h2 className="mt-1 text-xl font-bold sm:text-2xl">كل خدمات راحتك في منظومة واحدة</h2>
          </div>
        </div>

        <div className="relative h-56 sm:h-48">
          <AnimatePresence mode="wait">
            <motion.div
              key={items[index].id}
              initial={{ opacity: 0, x: 60 }}
              animate={{ opacity: 1, x: 0 }}
              exit={{ opacity: 0, x: -60 }}
              transition={{ duration: 0.45, ease: "easeInOut" }}
              className="absolute inset-0 flex flex-col items-center justify-center gap-4 sm:flex-row sm:gap-8"
            >
              <div className="relative flex size-24 shrink-0 items-center justify-center overflow-hidden rounded-2xl border border-border bg-white p-2 shadow-sm sm:size-32">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img
                  src={items[index].logo}
                  alt={items[index].name}
                  className="h-full w-full object-contain"
                />
              </div>
              <div className="text-center sm:text-start">
                <h3 className="text-xl font-bold sm:text-2xl">{items[index].name}</h3>
                <p className="mt-1 text-sm text-muted-foreground sm:text-base">{items[index].tagline}</p>
                <Button
                  size="sm"
                  variant="outline"
                  className="mt-3 h-8 gap-1.5 border-primary/20 bg-white text-xs text-primary hover:bg-primary/5"
                  render={
                    items[index].url === "#" ? undefined : (
                      <a href={items[index].url} target="_blank" rel="noopener noreferrer" aria-label={`زيارة ${items[index].name}`} />
                    )
                  }
                  disabled={items[index].url === "#"}
                >
                  {items[index].url === "#" ? "قريباً" : "زيارة المنصة"}
                  {items[index].url !== "#" ? <ExternalLink className="size-3" /> : null}
                </Button>
              </div>
            </motion.div>
          </AnimatePresence>
        </div>

        <div className="mt-6 flex flex-wrap items-center justify-center gap-3 sm:gap-4">
          {items.map((item, i) => (
            <button
              key={item.id}
              onClick={() => setIndex(i)}
              className={cn(
                "group relative flex size-10 items-center justify-center rounded-full border bg-white p-1.5 transition-all sm:size-12",
                i === index ? "border-primary shadow-md ring-2 ring-primary/20" : "border-border opacity-60 hover:opacity-100"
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
    </section>
  );
}
