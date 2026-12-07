import type { Metadata } from "next";
import { CartView } from "@/components/cart/cart-view";
import { commerce } from "@/lib/env";

export const metadata: Metadata = {
  title: "سلة المشتريات",
};

export default function CartPage() {
  return (
    <div className="mx-auto max-w-7xl space-y-8 px-4 py-10">
      <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">سلة المشتريات</p>
      <h1 className="text-3xl font-bold">سلة المشتريات</h1>
      <CartView shippingFlat={commerce.shippingFlat} freeThreshold={commerce.freeShippingThreshold} />
    </div>
  );
}
