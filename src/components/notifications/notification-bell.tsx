"use client";

import Link from "next/link";
import { useState } from "react";
import { Bell, CheckCircle2, FileText, MessageSquare, ShoppingBag, Sparkles, Store, Wrench } from "lucide-react";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

export type BellItem = {
  id: string;
  title: string;
  body: string;
  href: string | null;
  kind: string;
  read: boolean;
  createdAt: string; // ISO string from the server
};

const kindIcon: Record<string, typeof Bell> = {
  order: ShoppingBag,
  quote: FileText,
  service: Wrench,
  lead: MessageSquare,
  review: Sparkles,
  company: Store,
  subscription: Sparkles,
  success: CheckCircle2,
  info: Bell,
};

export function NotificationBell({ items, label = "الإشعارات", dark = false }: { items: BellItem[]; label?: string; dark?: boolean }) {
  const [open, setOpen] = useState(false);
  const [seen, setSeen] = useState<Set<string>>(() => new Set(items.filter((item) => item.read).map((item) => item.id)));
  const unread = items.filter((item) => !seen.has(item.id)).length;

  return (
    <div className="relative">
      <Button
        variant="ghost"
        size="icon"
        aria-label={label}
        aria-expanded={open}
        onClick={() => setOpen((value) => !value)}
        className={cn("relative", dark && "text-primary-foreground hover:bg-white/10 hover:text-primary-foreground")}
      >
        <Bell className="size-5" />
        {unread > 0 ? (
          <span className="absolute -end-0.5 -top-0.5 grid min-w-[18px] place-items-center rounded-full bg-destructive px-1 text-[10px] font-semibold leading-[18px] text-destructive-foreground">
            {unread > 9 ? "9+" : unread}
          </span>
        ) : null}
      </Button>

      {open ? (
        <>
          <button
            aria-label="إغلاق الإشعارات"
            className="fixed inset-0 z-40 cursor-default"
            onClick={() => setOpen(false)}
          />
          <div className="absolute end-0 top-12 z-50 w-[min(360px,calc(100vw-2rem))] overflow-hidden rounded-xl border border-border bg-card shadow-xl">
            <div className="flex items-center justify-between border-b border-border bg-secondary/40 px-4 py-3">
              <p className="text-sm font-bold">{label}</p>
              <button
                className="text-xs font-medium text-primary hover:underline"
                onClick={() => setSeen(new Set(items.map((item) => item.id)))}
              >
                تعليم الكل كمقروء
              </button>
            </div>
            <div className="max-h-[380px] overflow-y-auto">
              {items.length === 0 ? (
                <p className="px-4 py-10 text-center text-sm text-muted-foreground">لا توجد إشعارات حالياً</p>
              ) : (
                items.map((item) => {
                  const Icon = kindIcon[item.kind] ?? Bell;
                  const isUnread = !seen.has(item.id);
                  const content = (
                    <div className="flex gap-3 px-4 py-3">
                      <span
                        className={cn(
                          "mt-0.5 grid size-8 shrink-0 place-items-center rounded-full",
                          isUnread ? "bg-primary/10 text-primary" : "bg-muted text-muted-foreground",
                        )}
                      >
                        <Icon className="size-4" />
                      </span>
                      <span className="min-w-0 flex-1">
                        <span className={cn("block text-sm", isUnread ? "font-bold" : "font-medium")}>{item.title}</span>
                        <span className="mt-0.5 block truncate text-xs text-muted-foreground">{item.body}</span>
                        <span className="mt-1 block text-[11px] text-muted-foreground">
                          {new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(new Date(item.createdAt))}
                        </span>
                      </span>
                      {isUnread ? <span className="mt-2 size-2 shrink-0 rounded-full bg-primary" /> : null}
                    </div>
                  );
                  return item.href ? (
                    <Link
                      key={item.id}
                      href={item.href}
                      onClick={() => {
                        setSeen((prev) => new Set(prev).add(item.id));
                        setOpen(false);
                      }}
                      className="block border-b border-border last:border-0 hover:bg-secondary/50"
                    >
                      {content}
                    </Link>
                  ) : (
                    <div key={item.id} className="border-b border-border last:border-0">{content}</div>
                  );
                })
              )}
            </div>
          </div>
        </>
      ) : null}
    </div>
  );
}
