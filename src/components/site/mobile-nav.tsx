"use client";

import Link from "next/link";
import { useState } from "react";
import { Menu, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { mainNav, storeCategories } from "@/components/site/nav";
import { Logo } from "@/components/site/logo";

export function MobileNav() {
  const [open, setOpen] = useState(false);

  return (
    <>
      <Button variant="ghost" size="icon" className="md:hidden" aria-label="فتح القائمة" onClick={() => setOpen(true)}>
        <Menu className="size-5" />
      </Button>

      {open ? (
        <div className="fixed inset-0 z-[70] md:hidden">
          <div className="absolute inset-0 bg-black/40" onClick={() => setOpen(false)} />
          <div className="absolute inset-x-0 top-0 h-full w-full overflow-y-auto bg-background p-5 shadow-2xl sm:inset-x-auto sm:end-0 sm:w-80 sm:max-w-[85vw]">
            <div className="mb-6 flex items-center justify-between">
              <Logo className="h-12 w-12" />
              <Button variant="ghost" size="icon" aria-label="إغلاق" onClick={() => setOpen(false)}>
                <X className="size-5" />
              </Button>
            </div>
            <nav className="flex flex-col gap-1 border-b pb-4">
              {mainNav.map((item) => (
                <Link
                  key={item.href}
                  href={item.href}
                  {...("external" in item && item.external ? { target: "_blank", rel: "noopener noreferrer" } : {})}
                  onClick={() => setOpen(false)}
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
                  onClick={() => setOpen(false)}
                  className="block px-3 py-2 text-sm text-muted-foreground hover:text-foreground"
                >
                  {item.label}
                </Link>
              ))}
            </div>
          </div>
        </div>
      ) : null}
    </>
  );
}
