import { formatSar, percentOff } from "@/lib/money";
import { cn } from "@/lib/utils";

type PriceProps = {
  price: number;
  comparePrice?: number | null;
  className?: string;
  size?: "sm" | "md" | "lg";
};

export function Price({ price, comparePrice, className, size = "md" }: PriceProps) {
  const off = comparePrice ? percentOff(price, comparePrice) : 0;
  return (
    <div className={cn("flex flex-wrap items-baseline gap-x-2 gap-y-1", className)}>
      <span
        className={cn(
          "font-semibold tabular-nums text-foreground",
          size === "sm" && "text-sm",
          size === "md" && "text-base",
          size === "lg" && "text-2xl",
        )}
      >
        {formatSar(price)}
      </span>
      {comparePrice ? (
        <span className="text-xs tabular-nums text-muted-foreground line-through">{formatSar(comparePrice)}</span>
      ) : null}
      {off > 0 ? (
        <span className="bg-destructive/10 px-1.5 py-0.5 text-[11px] font-medium text-destructive">وفّر {off}%</span>
      ) : null}
    </div>
  );
}
