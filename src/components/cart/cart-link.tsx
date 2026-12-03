"use client";

import Link from "next/link";
import { ShoppingBag } from "lucide-react";
import { Button } from "@/components/ui/button";
import { useCart } from "@/lib/cart";

export function CartLink() {
  const { count, ready } = useCart();

  return (
    <Button variant="ghost" size="icon" className="relative" aria-label="سلة المشتريات" render={<Link href="/cart" />}>
      <ShoppingBag className="size-5" />
      {ready && count > 0 ? (
        <span className="absolute -end-0.5 -top-0.5 grid min-w-[18px] place-items-center rounded-full bg-primary px-1 text-[10px] font-semibold leading-[18px] text-primary-foreground">
          {count}
        </span>
      ) : null}
    </Button>
  );
}
