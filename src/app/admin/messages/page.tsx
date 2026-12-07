import { CustomerMessageComposer } from "@/components/admin/customer-message-composer";
import { db } from "@/lib/db";

export const dynamic = "force-dynamic";

export default async function AdminMessagesPage() {
  const customers = await db.user.findMany({
    where: { role: "customer" },
    select: { id: true, name: true, email: true, phone: true },
    orderBy: { createdAt: "desc" },
  });

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">رسائل العملاء</h1>
        <p className="text-sm text-muted-foreground">
          {customers.length} عميل مسجّل. يمكنك إرسال بريد إلكتروني أو رسالة نصية لعميل واحد أو لجميع العملاء.
        </p>
      </div>

      <CustomerMessageComposer customers={customers} />
    </div>
  );
}
