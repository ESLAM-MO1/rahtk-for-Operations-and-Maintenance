"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { z } from "zod";
import { db } from "@/lib/db";
import { getSessionUser, requireAdmin } from "@/lib/session";
import { reference } from "@/lib/reference";
import { notifyQuoteAccepted } from "@/lib/mail";
import { notifyAdmins } from "@/modules/notifications/create";

function text(formData: FormData, key: string) {
  const value = formData.get(key);
  return typeof value === "string" ? value.trim() : "";
}

const messageSchema = z.string().trim().min(1, "اكتب رسالة أولاً").max(4000, "الرسالة طويلة جداً");

/** Customer sends a message inside the quote thread. */
export async function sendChatMessageAction(formData: FormData) {
  const user = await getSessionUser();
  if (!user) redirect("/account");

  const quoteId = text(formData, "quoteId");
  const body = messageSchema.safeParse(text(formData, "body"));
  if (!quoteId || !body.success) redirect("/account");

  const quote = await db.quote.findUnique({ where: { id: quoteId }, select: { id: true, number: true, userId: true } });
  if (!quote) redirect("/account");
  // Customers may only write on their own quote.
  if (quote.userId !== user.id) redirect("/account");

  await db.chatMessage.create({
    data: {
      quoteId,
      userId: user.id,
      authorId: user.id,
      authorRole: "customer",
      body: body.data,
    },
  });

  await notifyAdmins({
    title: "رسالة جديدة من عميل",
    body: `${quote.number} — ${body.data.slice(0, 120)}`,
    href: `/admin/requests?quote=${quote.number}`,
    kind: "lead",
  });

  revalidatePath(`/account/quotes/${quote.number}`);
  revalidatePath("/admin/requests");
  redirect(`/account/quotes/${quote.number}`);
}

/** Admin replies inside the quote thread. */
export async function adminSendChatMessageAction(formData: FormData) {
  const admin = await requireAdmin();
  const quoteId = text(formData, "quoteId");
  const body = messageSchema.safeParse(text(formData, "body"));
  if (!quoteId || !body.success) redirect("/admin/requests");

  const quote = await db.quote.findUnique({ where: { id: quoteId }, select: { id: true, number: true, userId: true } });
  if (!quote) redirect("/admin/requests");

  await db.chatMessage.create({
    data: {
      quoteId,
      userId: quote.userId,
      authorId: admin.id,
      authorRole: "admin",
      body: body.data,
    },
  });

  if (quote.userId) {
    await db.notification.create({
      data: {
        userId: quote.userId,
        title: "رسالة جديدة من فريق المبيعات",
        body: body.data.slice(0, 120),
        href: `/account/quotes/${quote.number}`,
        kind: "quote",
      },
    });
  }

  revalidatePath(`/account/quotes/${quote.number}`);
  revalidatePath("/admin/requests");
  redirect(`/admin/requests?quote=${quote.number}`);
}

/**
 * Admin accepts the quote ("تم القبول"):
 *  - the quote moves to the customer's profile
 *  - a chat thread is opened between customer and admin
 *  - a contract draft is created so the admin can fill it in and send
 */
export async function acceptQuoteAction(formData: FormData) {
  const admin = await requireAdmin();
  const quoteId = text(formData, "quoteId");
  if (!quoteId) redirect("/admin/requests");

  const quote = await db.quote.findUnique({
    where: { id: quoteId },
    select: { id: true, number: true, userId: true, contactName: true, email: true, phone: true, status: true },
  });
  if (!quote) redirect("/admin/requests");

  await db.quote.update({ where: { id: quoteId }, data: { status: "won" } });

  // Attach the quote to the customer account when we can resolve one.
  let userId = quote.userId;
  if (!userId && quote.email) {
    const user = await db.user.findUnique({ where: { email: quote.email }, select: { id: true } });
    if (user) {
      userId = user.id;
      await db.quote.update({ where: { id: quoteId }, data: { userId: user.id } });
    }
  }

  // Open the conversation thread if it does not exist yet.
  const existingThread = await db.chatMessage.findFirst({ where: { quoteId }, select: { id: true } });
  if (!existingThread) {
    await db.chatMessage.create({
      data: {
        quoteId,
        userId,
        authorId: admin.id,
        authorRole: "admin",
        kind: "quote_update",
        body: "تم قبول عرض السعر. نرحّب بك وننتقل لتأكيد تفاصيل الاتفاقية — ستجد نموذج العقد بالأسفل لتعبئته وإرساله.",
      },
    });
  }

  // Create the contract draft (blank form the admin fills and sends).
  const existingContract = await db.contract.findUnique({ where: { quoteId }, select: { id: true } });
  if (!existingContract) {
    await db.contract.create({
      data: {
        quoteId,
        userId,
        number: reference("CT"),
        status: "draft",
        clientName: quote.contactName,
        clientEmail: quote.email,
        phone: quote.phone,
      },
    });
  }

  if (userId) {
    await db.notification.create({
      data: {
        userId,
        title: "تم قبول عرض السعر",
        body: `عرض السعر رقم ${quote.number} — يمكنك مراجعة المحادثة والعقد`,
        href: `/account/quotes/${quote.number}`,
        kind: "quote",
      },
    });

    if (quote.email) {
      await notifyQuoteAccepted({
        to: quote.email,
        name: quote.contactName,
        number: quote.number,
      }).catch(() => undefined);
    }
  }

  revalidatePath("/admin/requests");
  revalidatePath("/account");
  revalidatePath(`/account/quotes/${quote.number}`);
  redirect(`/admin/requests?accepted=${quote.number}`);
}
