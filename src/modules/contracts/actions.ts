"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { z } from "zod";
import { db } from "@/lib/db";
import { requireAdmin, getSessionUser } from "@/lib/session";
import { reference } from "@/lib/reference";
import {
  CONTRACT_SERVICE_TYPES,
  ENTITY_TYPES,
} from "@/lib/labels";
import {
  emptyContractData,
  renderContractText,
  type ContractData,
} from "@/lib/contract-template";
import { sendContractEmail } from "@/lib/mail";
import { readNationalAddress, formatNationalAddress } from "@/lib/national-address";
import { notifyAdmins, notifyCustomer } from "@/modules/notifications/create";

function str(formData: FormData, key: string) {
  const value = formData.get(key);
  return typeof value === "string" ? value.trim() : "";
}

/**
 * The contract form shows the 7 national-address fields for each party, but
 * older contracts only have a free-text line. Keep that line until at least
 * three of the structured fields are actually filled in.
 */
function nationalAddressText(formData: FormData, prefix = ""): string {
  const address = readNationalAddress(formData, prefix);
  const filled = Object.values(address).filter((value) => value.trim().length > 0).length;
  return filled >= 3 ? formatNationalAddress(address) : "";
}

function num(formData: FormData, key: string) {
  const value = Number(str(formData, key));
  return Number.isFinite(value) ? value : null;
}

const contractSchema = z.object({
  firstPartyCr: z.string().trim().max(120).optional(),
  firstPartyAddress: z.string().trim().max(500).optional(),
  firstPartyNationalAddress: z.string().trim().max(500).optional(),
  firstPartyEmail: z.string().trim().max(160).optional(),
  firstPartyRep: z.string().trim().max(120).optional(),
  clientName: z.string().trim().min(2, "اسم العميل مطلوب"),
  entityType: z.enum(ENTITY_TYPES),
  entityName: z.string().trim().max(160).optional(),
  crNumber: z.string().trim().max(80).optional(),
  address: z.string().trim().max(500).optional(),
  clientNationalAddress: z.string().trim().max(500).optional(),
  phone: z.string().trim().max(40).optional(),
  email: z.string().trim().max(160).optional(),
  rep: z.string().trim().max(160).optional(),
  duration: z.string().trim().max(40),
  startDate: z.string().trim().max(40),
  endDate: z.string().trim().max(40),
  services: z.array(z.string()),
  contractValue: z.string().trim().max(80).optional(),
  paymentMethod: z.string().trim().max(40),
  settlementMethod: z.string().trim().max(40),
  responseHours: z.string().trim().max(40),
  warrantyDays: z.string().trim().max(20),
  notes: z.string().trim().max(2000).optional(),
});

/** Admin: create or update a contract for a quote and send it to the customer. */
export async function saveContractAction(formData: FormData) {
  const admin = await requireAdmin();
  const quoteId = str(formData, "quoteId");
  if (!quoteId) redirect("/admin/requests?error=contract");

  const services = formData
    .getAll("services")
    .map((value) => (typeof value === "string" ? value : ""))
    .filter((value) => (CONTRACT_SERVICE_TYPES as readonly { value: string }[]).some((t) => t.value === value));

  const firstPartyNationalAddress = nationalAddressText(formData, "first-");
  const clientNationalAddress = nationalAddressText(formData);

  const parsed = contractSchema.safeParse({
    firstPartyCr: str(formData, "firstPartyCr"),
    firstPartyAddress: firstPartyNationalAddress || str(formData, "firstPartyAddress"),
    firstPartyNationalAddress,
    firstPartyEmail: str(formData, "firstPartyEmail"),
    firstPartyRep: str(formData, "firstPartyRep"),
    clientName: str(formData, "clientName"),
    entityType: str(formData, "entityType"),
    entityName: str(formData, "entityName"),
    crNumber: str(formData, "crNumber"),
    address: clientNationalAddress || str(formData, "address"),
    clientNationalAddress,
    phone: str(formData, "phone"),
    email: str(formData, "email"),
    rep: str(formData, "rep"),
    duration: str(formData, "duration"),
    startDate: str(formData, "startDate"),
    endDate: str(formData, "endDate"),
    services,
    contractValue: str(formData, "contractValue"),
    paymentMethod: str(formData, "paymentMethod"),
    settlementMethod: str(formData, "settlementMethod"),
    responseHours: str(formData, "responseHours"),
    warrantyDays: str(formData, "warrantyDays"),
    notes: str(formData, "notes"),
  });

  if (!parsed.success) redirect("/admin/requests?error=contract-data");

  const quote = await db.quote.findUnique({ where: { id: quoteId } });
  if (!quote) redirect("/admin/requests?error=contract");

  const data = { ...emptyContractData, ...parsed.data } as ContractData;
  const existing = await db.contract.findUnique({ where: { quoteId } });

  // Resolve the customer account even when the quote was submitted anonymously.
  let customerId = quote.userId;
  if (!customerId && data.email) {
    const match = await db.user.findUnique({ where: { email: data.email }, select: { id: true } });
    if (match) {
      customerId = match.id;
      await db.quote.update({ where: { id: quoteId }, data: { userId: match.id } });
    }
  }

  let recipient = data.email || quote.email;
  if (!recipient && customerId) {
    const owner = await db.user.findUnique({ where: { id: customerId }, select: { email: true } });
    recipient = owner?.email ?? null;
  }
  if (!recipient) redirect("/admin/requests?error=noemail");

  const payload = {
    data: data as unknown as object,
    clientName: data.clientName,
    clientEmail: data.email || quote.email,
    phone: data.phone || quote.phone,
    entityType: data.entityType,
    entityName: data.entityName,
  };

  const contract = existing
    ? await db.contract.update({
        where: { id: existing.id },
        data: { ...payload, status: "sent", sentAt: new Date() },
      })
    : await db.contract.create({
        data: {
          quoteId,
          userId: customerId,
          number: reference("CT"),
          ...payload,
          status: "sent",
          sentAt: new Date(),
        },
      });

  // Notify the customer in the chat thread so they see it in one place.
  await db.chatMessage.create({
    data: {
      quoteId,
      userId: quote.userId,
      authorId: admin.id,
      authorRole: "admin",
      kind: "contract",
      body: `تم إرسال عقد الاتفاقية رقم ${contract.number} — يرجى مراجعته والموافقة عليه.`,
    },
  });

  // Bell: both sides see the handover immediately.
  await notifyCustomer(customerId, {
    title: "تم إرسال عقد الاتفاقية",
    body: `عقد رقم ${contract.number} بانتظار مراجعتك وتوقيعك`,
    href: `/account/quotes/${quote.number}`,
    kind: "quote",
  });
  await notifyAdmins({
    title: "تم إرسال عقد الاتفاقية للعميل",
    body: `${contract.number} — ${data.clientName}`,
    href: `/admin/requests?quote=${quote.number}`,
    kind: "quote",
  });

  let mailFailed = false;
  try {
    await sendContractEmail({
      to: recipient,
      clientName: data.clientName,
      contractNumber: contract.number,
      text: renderContractText(data),
    });
  } catch (error) {
    mailFailed = true;
    console.error(`[contract] failed to email ${contract.number} to ${recipient}:`, error);
  }

  revalidatePath("/admin/requests");
  revalidatePath("/account");
  revalidatePath(`/account/quotes/${quote.number}`);
  redirect(`/admin/requests?sent=${contract.number}${mailFailed ? "&mailfail=1" : ""}`);
}

/** Customer: sign the agreement electronically. */
export async function agreeContractAction(formData: FormData) {
  const user = await getSessionUser();
  if (!user) redirect("/account");

  const contractNumber = str(formData, "contractNumber");
  if (!contractNumber) redirect("/account");

  const contract = await db.contract.findUnique({ where: { number: contractNumber } });
  if (!contract) redirect("/account");

  // A customer may only sign their own contract.
  if (contract.userId && contract.userId !== user.id) redirect("/account");

  await db.contract.update({
    where: { id: contract.id },
    data: { status: "agreed", agreedAt: new Date() },
  });

  await db.chatMessage.create({
    data: {
      quoteId: contract.quoteId,
      userId: user.id,
      authorId: user.id,
      authorRole: "customer",
      kind: "system",
      body: "وافق العميل على بنود العقد إلكترونياً.",
    },
  });

  const quote = await db.quote.findUnique({ where: { id: contract.quoteId }, select: { number: true } });
  if (quote) {
    await db.quote.update({ where: { id: contract.quoteId }, data: { status: "won" } });
    await notifyAdmins({
      title: "وقع العميل على عقد الاتفاقية",
      body: `${contract.number} — ${user.name ?? "العميل"}`,
      href: `/admin/requests?quote=${quote.number}`,
      kind: "quote",
    });
    await notifyCustomer(user.id, {
      title: "تم توقيع العقد بنجاح",
      body: `عقد رقم ${contract.number} — يمكنك متابعة الطلب من حسابك`,
      href: `/account/quotes/${quote.number}`,
      kind: "quote",
    });
    revalidatePath(`/account/quotes/${quote.number}`);
  }

  revalidatePath("/admin/requests");
  revalidatePath("/account");
  redirect(`/account/quotes/${contract.quoteId}?agreed=1`);
}
