"use client";

import Link from "next/link";
import { useEffect, useRef, useState, useTransition } from "react";
import {
  Bell,
  CheckCircle2,
  FileText,
  MessageSquare,
  ShoppingBag,
  Sparkles,
  Store,
  Wrench,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { markNotificationsReadAction } from "@/modules/notifications/actions";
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

const KIND_LABELS: Record<string, string> = {
  order: "طلب",
  quote: "عرض سعر",
  service: "خدمة",
  lead: "رسالة",
  review: "تقييم",
  company: "منشأة",
  subscription: "اشتراك",
  success: "تم بنجاح",
  info: "تنبيه",
};

export function NotificationBell({
  items,
  label = "الإشعارات",
  dark = false,
}: {
  items: BellItem[];
  label?: string;
  dark?: boolean;
}) {
  const [open, setOpen] = useState(false);
  const [seen, setSeen] = useState<Set<string>>(
    () => new Set(items.filter((item) => item.read).map((item) => item.id)),
  );
  const [pending, startTransition] = useTransition();
  const panelRef = useRef<HTMLDivElement>(null);

  // Keep the "seen" set in sync when the server sends a fresh list.
  useEffect(() => {
    setSeen((prev) => {
      const next = new Set(prev);
      for (const item of items) if (item.read) next.add(item.id);
      return next;
    });
  }, [items]);

  // Close the dropdown when clicking outside.
  useEffect(() => {
    if (!open) return;
    function onClick(event: MouseEvent) {
      if (panelRef.current && !panelRef.current.contains(event.target as Node)) setOpen(false);
    }
    document.addEventListener("mousedown", onClick);
    return () => document.removeEventListener("mousedown", onClick);
  }, [open]);

  const unread = items.filter((item) => !seen.has(item.id)).length;

  function markAllRead() {
    setSeen(new Set(items.map((item) => item.id)));
    const formData = new FormData();
    for (const item of items) formData.append("ids", item.id);
    startTransition(async () => {
      await markNotificationsReadAction(formData);
    });
  }

  function markOne(id: string) {
    setSeen((prev) => new Set(prev).add(id));
    const formData = new FormData();
    formData.append("ids", id);
    startTransition(async () => {
      await markNotificationsReadAction(formData);
    });
  }

  return (
    <div className="relative" ref={panelRef}>
      <Button
        variant="ghost"
        size="icon"
        aria-label={label}
        aria-expanded={open}
        onClick={() => setOpen((value) => !value)}
        className={cn(
          "relative",
          dark && "text-primary-foreground hover:bg-white/10 hover:text-primary-foreground",
        )}
      >
        <Bell className="size-5" />
        {unread > 0 ? (
          <span className="absolute -end-0.5 -top-0.5 grid min-w-[18px] place-items-center rounded-full bg-destructive px-1 text-[10px] font-semibold leading-[18px] text-destructive-foreground">
            {unread > 9 ? "9+" : unread}
          </span>
        ) : null}
      </Button>

      {open ? (
        <div className="fixed inset-x-4 top-16 z-[100] mx-auto w-[min(420px,calc(100vw-2rem))] overflow-hidden rounded-xl border border-border bg-card shadow-xl lg:absolute lg:inset-x-auto lg:end-0 lg:top-12 lg:mx-0 lg:w-[420px]">
          <div className="flex items-center justify-between border-b border-border bg-secondary/40 px-4 py-3">
            <p className="text-sm font-bold">{label}</p>
            <button
              type="button"
              disabled={pending}
              className="text-xs font-medium text-primary hover:underline disabled:opacity-50"
              onClick={markAllRead}
            >
              تعليم الكل كمقروء
            </button>
          </div>

          <div className="max-h-[400px] overflow-y-auto">
            {items.length === 0 ? (
              <div className="px-4 py-12 text-center">
                <Bell className="mx-auto size-8 text-muted-foreground/40" strokeWidth={1.4} />
                <p className="mt-3 text-sm font-medium">لا توجد إشعارات حالياً</p>
                <p className="mt-1 text-xs text-muted-foreground">ستصلك التنبيهات هنا فور ورودها.</p>
              </div>
            ) : (
              items.map((item) => {
                const Icon = kindIcon[item.kind] ?? Bell;
                const isUnread = !seen.has(item.id);
                const kindLabel = KIND_LABELS[item.kind] ?? "تنبيه";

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
                      <span className="flex items-center gap-2">
                        <span className={cn("block text-sm", isUnread ? "font-bold" : "font-medium")}>
                          {item.title}
                        </span>
                        <span className="shrink-0 rounded-full bg-secondary px-2 py-0.5 text-[10px] text-muted-foreground">
                          {kindLabel}
                        </span>
                      </span>
                      <span className="mt-0.5 block text-xs leading-6 text-muted-foreground">{item.body}</span>
                      <span className="mt-1 block text-[11px] text-muted-foreground">
                        {new Intl.DateTimeFormat("ar-SA", {
                          dateStyle: "medium",
                          timeStyle: "short",
                        }).format(new Date(item.createdAt))}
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
                      markOne(item.id);
                      setOpen(false);
                    }}
                    className="block border-b border-border last:border-0 hover:bg-secondary/50"
                  >
                    {content}
                  </Link>
                ) : (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => markOne(item.id)}
                    className="block w-full border-b border-border text-start last:border-0 hover:bg-secondary/50"
                  >
                    {content}
                  </button>
                );
              })
            )}
          </div>

          <div className="border-t border-border bg-secondary/30 px-4 py-2.5 text-center">
            <p className="text-[11px] text-muted-foreground">
              {unread > 0 ? `${unread} إشعار غير مقروء` : "كل الإشعارات مقروءة"}
            </p>
          </div>
        </div>
      ) : null}
    </div>
  );
}
