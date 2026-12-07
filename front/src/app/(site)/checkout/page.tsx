import type { Metadata } from "next";
import { CheckoutForm } from "@/components/cart/checkout-form";
import { commerce } from "@/lib/env";
import { getSessionUser } from "@/lib/session";
import { getPointsBalance } from "@/modules/points/queries";

export const metadata: Metadata = {
  title: "إتمام الطلب",
};

export const dynamic = "force-dynamic";

export default async function CheckoutPage({
  searchParams,
}: {
  searchParams: Promise<{ payment?: string; order?: string }>;
}) {
  const params = await searchParams;
  const user = await getSessionUser();
  const pointsBalance = user ? await getPointsBalance(user.id) : 0;

  return (
    <div className="mx-auto max-w-7xl space-y-8 px-4 py-10">
      <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">الدفع</p>
      <h1 className="text-3xl font-bold">إتمام الطلب</h1>
      <CheckoutForm
        defaults={{ name: user?.name ?? "", phone: user?.phone ?? "", email: user?.email ?? "" }}
        shippingFlat={commerce.shippingFlat}
        freeThreshold={commerce.freeShippingThreshold}
        paymentStatus={params.payment}
        orderNumber={params.order}
        pointsBalance={pointsBalance}
      />
    </div>
  );
}
