import { Metadata } from "next";
import { EcosystemGrid } from "@/components/site/ecosystem-grid";

export const metadata: Metadata = {
  title: "منظومة راحتك",
  description: "اكتشف كل منصات وتطبيقات راحتك: فاتورة راحتك، شحن راحتك، إنجاز راحتك، مزاد راحتك، أكاديمية ميثاق، وغيرها.",
};

export default function EcosystemPage() {
  return (
    <div className="mx-auto max-w-7xl px-4 py-10">
      <section className="relative overflow-hidden rounded-2xl bg-gradient-to-br from-primary to-primary/90 px-6 py-16 text-primary-foreground sm:px-10 sm:py-20">
        <div
          aria-hidden
          className="pointer-events-none absolute inset-0 bg-[radial-gradient(70%_60%_at_10%_10%,rgba(255,255,255,0.12),transparent_55%)]"
        />
        <div className="relative mx-auto max-w-3xl text-center">
          <h1 className="text-3xl font-bold leading-tight sm:text-4xl lg:text-5xl">منظومة راحتك التجارية</h1>
          <p className="mx-auto mt-5 max-w-2xl text-base leading-8 text-primary-foreground/80">
            كل خدمات راحتك في منظومة واحدة مترابطة: من التسوق والشحن إلى التمويل والإنجاز والتعليم. اختر المنصة
            اللي تناسبك، وحمّل التطبيق بمجرد ما يكون متاح.
          </p>
        </div>
      </section>

      <section className="mt-16">
        <EcosystemGrid />
      </section>
    </div>
  );
}
