import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { AdminNav } from "@/components/admin/admin-nav";
import { NotificationBell } from "@/components/notifications/notification-bell";
import { getSessionUser } from "@/lib/session";
import { listAdminNotifications } from "@/modules/notifications/queries";

export const metadata: Metadata = {
  title: "لوحة التحكم",
};

export const dynamic = "force-dynamic";

export default async function AdminLayout({ children }: { children: React.ReactNode }) {
  const user = await getSessionUser();
  if (!user) redirect("/account");
  if (user.role !== "admin" && user.role !== "staff") redirect("/account");

  const notifications = await listAdminNotifications();

  return (
    <div className="bg-secondary/40">
      <div className="mx-auto grid min-h-screen w-full max-w-7xl grid-cols-1 items-start gap-6 px-4 py-6 lg:grid-cols-[236px_minmax(0,1fr)] lg:gap-8">
        <aside className="min-w-0 lg:sticky lg:top-6">
          <div className="border bg-card">
            <div className="overflow-hidden rounded-t-xl border-b bg-primary px-5 py-4 text-primary-foreground">
              <div className="flex items-center justify-between gap-2">
                <div className="min-w-0">
                  <p className="text-xs font-medium">لوحة التحكم</p>
                  <p className="mt-1 truncate text-lg font-semibold">{user.name}</p>
                </div>
                <NotificationBell
                  items={notifications.map((item) => ({ ...item, createdAt: item.createdAt.toISOString() }))}
                  label="إشعارات الإدارة"
                  dark
                />
              </div>
            </div>
            <AdminNav />
          </div>
        </aside>
        <main className="min-w-0 pb-10 lg:border lg:bg-card lg:p-6">{children}</main>
      </div>
    </div>
  );
}
