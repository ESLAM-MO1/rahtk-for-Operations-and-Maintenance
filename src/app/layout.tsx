import type { Metadata, Viewport } from "next";
import localFont from "next/font/local";
import "./globals.css";
import { Toaster } from "@/components/ui/sonner";
import { CartProvider } from "@/lib/cart";

// Self-hosted so the site renders without any network access to Google Fonts.
const plex = localFont({
  src: [
    { path: "../../public/fonts/ibm-plex-arabic-400.woff2", weight: "300 500", style: "normal" },
    { path: "../../public/fonts/ibm-plex-arabic-700.woff2", weight: "600 700", style: "normal" },
  ],
  variable: "--font-ibm-plex",
  display: "swap",
});

export const metadata: Metadata = {
  title: {
    default: "راحتك للتشغيل والصيانة | مصنع منظفات ومتجر إلكتروني",
    template: "%s | راحتك",
  },
  description:
    "مصنع راحتك للمنظفات: صابون ومطهرات ومنظفات منزلية وصناعية، مع متجر إلكتروني وأسعار جملة وخدمات تشغيل وصيانة.",
  icons: {
    icon: [
      { url: "/favicon.ico", sizes: "any" },
      { url: "/brand/logo.png", type: "image/png", sizes: "945x875" },
    ],
    apple: "/brand/logo.png",
  },
};

export const viewport: Viewport = {
  themeColor: "#1B5E3E",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="ar" dir="rtl" className={`${plex.variable} h-full antialiased`}>
      <head>
        <link rel="preload" as="image" href="/brand/hero-delivery.webp" fetchPriority="high" />
      </head>
      <body className="flex min-h-full flex-col">
        <CartProvider>
          <div className="flex flex-1 flex-col">{children}</div>
          <Toaster position="top-center" richColors />
        </CartProvider>
      </body>
    </html>
  );
}
