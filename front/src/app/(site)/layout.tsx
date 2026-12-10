import { SiteHeader } from "@/components/site/site-header";
import { SiteFooter } from "@/components/site/site-footer";
import { getContactInfo, getSocialLinks } from "@/modules/content/queries";
import { getSessionUser } from "@/lib/session";
import { listMyNotifications } from "@/modules/notifications/queries";

export const dynamic = "force-dynamic";

export default async function SiteLayout({ children }: { children: React.ReactNode }) {
  const user = await getSessionUser();
  const isCustomer = Boolean(user && user.role !== "admin" && user.role !== "staff");
  const [notifications, contact, social] = await Promise.all([
    isCustomer ? listMyNotifications() : Promise.resolve([]),
    getContactInfo(),
    getSocialLinks(),
  ]);

  return (
    <>
      <SiteHeader
        whatsappNumber={contact.whatsapp}
        notifications={notifications.map((item) => ({ ...item, createdAt: item.createdAt.toISOString() }))}
        notificationsActive={isCustomer}
      />
      <main className="flex-1">{children}</main>
      <SiteFooter contact={contact} social={social} />
    </>
  );
}
