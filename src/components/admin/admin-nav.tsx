"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { Boxes, BriefcaseBusiness, Building2, ClipboardList, FileText, GraduationCap, LayoutDashboard, MessageSquare, Package, RefreshCcw, Settings, ShoppingCart, Tags, UserRound, Users, UserPlus, Mail } from "lucide-react";
import { cn } from "@/lib/utils";

const links = [
  { href: "/admin", label: "نظرة عامة", icon: LayoutDashboard },
  { href: "/admin/orders", label: "الطلبات", icon: ShoppingCart },
  { href: "/admin/subscriptions", label: "الاشتراكات", icon: RefreshCcw },
  { href: "/admin/requests", label: "الطلبات الواردة", icon: ClipboardList },
  { href: "/admin/referrals", label: "ترشيحات العملاء", icon: UserPlus },
  { href: "/admin/careers", label: "التوظيف", icon: BriefcaseBusiness },
  { href: "/admin/training", label: "التدريب", icon: GraduationCap },
  { href: "/admin/messages", label: "رسائل العملاء", icon: MessageSquare },
  { href: "/admin/newsletter", label: "النشرة البريدية", icon: Mail },
  { href: "/admin/products", label: "المنتجات", icon: Boxes },
  { href: "/admin/categories", label: "الأقسام", icon: Tags },
  { href: "/admin/packages", label: "الباقات", icon: Package },
  { href: "/admin/companies", label: "حسابات المنشآت", icon: Building2 },
  { href: "/admin/customers", label: "الحسابات", icon: Users },
  { href: "/admin/content", label: "المحتوى والأسئلة", icon: FileText },
  { href: "/admin/settings", label: "الإعدادات", icon: Settings },
];

export function AdminNav() {
  const pathname = usePathname();

  return (
    <nav className="flex flex-col gap-0.5 p-2">
      {links.map((item) => {
        const active = item.href === "/admin" ? pathname === "/admin" : pathname.startsWith(item.href);
        return (
          <Link
            key={item.href}
            href={item.href}
            className={cn(
              "flex items-center gap-2.5 rounded-md px-3 py-2 text-sm transition-colors",
              active
                ? "bg-primary/10 font-medium text-primary"
                : "text-muted-foreground hover:bg-secondary hover:text-foreground",
            )}
          >
            <item.icon className="size-4 shrink-0" strokeWidth={1.75} />
            <span className="truncate">{item.label}</span>
          </Link>
        );
      })}

      <div className="my-1 border-t" />

      <Link
        href="/account"
        className="flex items-center gap-2.5 rounded-md px-3 py-2 text-sm text-muted-foreground transition-colors hover:bg-secondary hover:text-foreground"
      >
        <UserRound className="size-4 shrink-0" strokeWidth={1.75} />
        العودة للمتجر
      </Link>
    </nav>
  );
}
