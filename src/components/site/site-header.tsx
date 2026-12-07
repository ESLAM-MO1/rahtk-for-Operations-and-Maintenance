"use client";

import Link from "next/link";
import { Search, User, Phone, Menu, X } from "lucide-react";
import { useEffect, useState } from "react";
import { createPortal } from "react-dom";
import { Button } from "@/components/ui/button";
import { Logo } from "@/components/site/logo";
import { CartLink } from "@/components/cart/cart-link";
import { mainNav, storeCategories } from "@/components/site/nav";
import { NotificationBell, type BellItem } from "@/components/notifications/notification-bell";
import { cn } from "@/lib/utils";

function WhatsAppLink({ number, className }: { number: string; className?: string }) {
  return (
    <a
      href={`https://wa.me/${number}`}
      className={cn("inline-flex items-center gap-1.5 hover:underline underline-offset-4", className)}
    >
      <Phone className="size-3" />
      واتساب
    </a>
  );
}

export function SiteHeader({
  whatsappNumber,
  notifications = [],
  notificationsActive = false,
}: {
  whatsappNumber: string;
  notifications?: BellItem[];
  notificationsActive?: boolean;
}) {
  const [mobileOpen, setMobileOpen] = useState(false);

  useEffect(() => {
    if (!mobileOpen) return;
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key === "Escape") setMobileOpen(false);
    };
    document.addEventListener("keydown", onKeyDown);
    document.body.style.overflow = "hidden";
    return () => {
      document.removeEventListener("keydown", onKeyDown);
      document.body.style.overflow = "";
    };
  }, [mobileOpen]);

  return (
    <>
      <header className={cn("sticky top-0 border-b border-border bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/80", mobileOpen ? "z-[60]" : "z-40")}>
      {/* Top utility bar — dark green, inspired by the reference site's clean band */}
      <div className="bg-primary text-primary-foreground">
        <div className="mx-auto flex h-9 max-w-7xl items-center justify-between px-4 text-xs">
          <div className="hidden items-center gap-4 sm:flex">
            <span>توصيل سريع داخل الرياض</span>
            <span aria-hidden className="h-3 w-px bg-primary-foreground/25" />
            <span>ضمان استرجاع ٧ أيام</span>
          </div>
          <div className="ms-auto flex items-center gap-4">
            <WhatsAppLink number={whatsappNumber} className="text-primary-foreground/90" />
            <span aria-hidden className="hidden h-3 w-px bg-primary-foreground/25 sm:block" />
            <a href={`tel:${whatsappNumber}`} className="hidden hover:underline sm:inline">
              {whatsappNumber}
            </a>
          </div>
        </div>
      </div>

      {/* Main header row */}
      <div className="mx-auto flex h-24 max-w-7xl items-center gap-4 px-4">
        <Button
          variant="ghost"
          size="icon"
          className="md:hidden"
          aria-label="فتح القائمة"
          onClick={() => setMobileOpen(true)}
        >
          <Menu className="size-5" />
        </Button>

        <Link href="/" className="flex items-center gap-3">
          <Logo className="h-16 w-16" linked={false} />
          <div className="hidden flex-col leading-tight sm:flex">
            <span className="text-xl font-bold tracking-tight text-primary">راحتك</span>
            <span className="text-[11px] font-medium text-muted-foreground">للتشغيل والصيانة</span>
          </div>
        </Link>

        {/* Desktop nav */}
        <nav className="me-auto ms-6 hidden items-center gap-1 lg:flex">
          {mainNav.map((item) => (
            <Link
              key={item.href}
              href={item.href}
              {...("external" in item && item.external ? { target: "_blank", rel: "noopener noreferrer" } : {})}
              className="rounded-md px-3 py-2 text-sm font-medium text-foreground/80 transition-colors hover:bg-secondary hover:text-primary"
            >
              {item.label}
            </Link>
          ))}
        </nav>

        <div className="me-0 ms-auto flex items-center gap-1 sm:gap-2">
          {notifications.length > 0 || notificationsActive ? (
            <NotificationBell items={notifications} label="إشعاراتك" />
          ) : null}
          <Button variant="ghost" size="icon" aria-label="بحث" render={<Link href="/search" />}>
            <Search className="size-5" />
          </Button>
          <Button variant="ghost" size="icon" aria-label="حسابي" render={<Link href="/account" />}>
            <User className="size-5" />
          </Button>
          <CartLink />
        </div>
      </div>

      </header>

      {/*
        Mobile menu overlay. MUST stay outside <header>: the header uses
        backdrop-blur, and any element with a backdrop-filter becomes the
        containing block for position:fixed descendants — which used to clip
        this overlay to the header's height instead of the whole viewport.
      */}
      {mobileOpen && typeof document !== "undefined"
        ? createPortal(
            <div className="fixed inset-0 z-[100] md:hidden" style={{ height: "100dvh" }}>
          <div className="absolute inset-0 bg-black/50" onClick={() => setMobileOpen(false)} />
          <div className="absolute inset-x-0 top-0 h-[100dvh] w-full overflow-y-auto overscroll-contain bg-background p-5 shadow-2xl sm:inset-x-auto sm:end-0 sm:h-full sm:w-80 sm:max-w-[85vw]" dir="rtl">
            <div className="mb-6 flex items-center justify-between">
              <Logo className="h-12 w-12" />
              <Button variant="ghost" size="icon" aria-label="إغلاق" onClick={() => setMobileOpen(false)}>
                <X className="size-5" />
              </Button>
            </div>
            <nav className="flex flex-col gap-1 border-b pb-4">
              {mainNav.map((item) => (
                <Link
                  key={item.href}
                  href={item.href}
                  {...("external" in item && item.external ? { target: "_blank", rel: "noopener noreferrer" } : {})}
                  onClick={() => setMobileOpen(false)}
                  className="rounded-md px-3 py-2.5 text-sm font-medium hover:bg-secondary"
                >
                  {item.label}
                </Link>
              ))}
            </nav>
            <div className="pt-4">
              <p className="mb-2 px-3 text-xs font-medium text-muted-foreground">أقسام المتجر</p>
              {storeCategories.map((item) => (
                <Link
                  key={item.href}
                  href={item.href}
                  onClick={() => setMobileOpen(false)}
                  className="block px-3 py-2 text-sm text-muted-foreground hover:text-foreground"
                >
                  {item.label}
                </Link>
              ))}
            </div>
              </div>
            </div>,
            document.body,
          )
        : null}
    </>
  );
}
