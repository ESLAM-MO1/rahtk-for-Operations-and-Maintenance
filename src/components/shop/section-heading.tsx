import Link from "next/link";
import { cn } from "@/lib/utils";

type SectionHeadingProps = {
  title: string;
  subtitle?: string;
  action?: { label: string; href: string };
  align?: "start" | "center";
  className?: string;
};

export function SectionHeading({ title, subtitle, action, align = "start", className }: SectionHeadingProps) {
  return (
    <div
      className={cn(
        "mb-8 flex flex-wrap items-end justify-between gap-x-6 gap-y-3 border-b border-border pb-4",
        align === "center" && "justify-center border-0 text-center",
        className,
      )}
    >
      <div className={cn("space-y-1.5", align === "center" && "mx-auto")}>
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">راحتك</p>
        <h2 className="text-2xl font-bold leading-snug sm:text-[30px]">{title}</h2>
        {subtitle ? <p className="text-sm leading-7 text-muted-foreground">{subtitle}</p> : null}
      </div>
      {action ? (
        <Link
          href={action.href}
          className="whitespace-nowrap rounded-md border border-border px-3 py-1.5 text-sm font-medium transition-colors hover:border-primary hover:text-primary"
        >
          {action.label}
        </Link>
      ) : null}
    </div>
  );
}
