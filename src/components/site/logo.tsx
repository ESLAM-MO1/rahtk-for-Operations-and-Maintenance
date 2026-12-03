import Link from "next/link";
import { cn } from "@/lib/utils";

export function Logo({ className, linked = true }: { className?: string; linked?: boolean }) {
  const image = (
    // eslint-disable-next-line @next/next/no-img-element
    <img src="/brand/logo.png" alt="راحتك" className="h-full w-full object-contain" />
  );

  if (!linked) {
    return <span className={cn("flex items-center", className)}>{image}</span>;
  }

  return (
    <Link href="/" className={cn("flex items-center", className)} aria-label="راحتك - الصفحة الرئيسية">
      {image}
    </Link>
  );
}
