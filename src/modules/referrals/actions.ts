"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { z } from "zod";
import { db } from "@/lib/db";
import { getSessionUser, requireAdmin } from "@/lib/session";
import { reference } from "@/lib/reference";
import { normalizePhone, phonePattern } from "@/lib/phone";
import { notifyReferralReceived } from "@/lib/mail";
import {
  REFERRAL_AREAS,
  REFERRAL_HOUSING_TYPES,
  REFERRAL_SERVICES,
  REFERRAL_STATUSES,
  type ReferralStatus,
} from "@/lib/labels";

const phone = z.string().trim().regex(phonePattern, "أدخل رقم جوال صحيح مع كود البلاد");

const clientSchema = z.object({
  clientName: z.string().trim().min(2, "اسم العميل مطلوب"),
  clientPhone: phone,
  area: z.enum(REFERRAL_AREAS),
  district: z.string().trim().min(2, "الحي مطلوب"),
  workplace: z.string().trim().optional(),
  familySize: z.number().int().min(1).max(50).optional(),
  housingType: z.enum(REFERRAL_HOUSING_TYPES),
  services: z.array(z.string()),
  note: z.string().trim().optional(),
});

const referralSchema = z.object({
  referrerName: z.string().trim().min(2, "اسم المرشح مطلوب"),
  referrerPhone: phone,
  referrerEmail: z.string().trim().optional(),
  clients: z.array(clientSchema).min(1, "أضف عميلاً واحداً على الأقل"),
  consent: z.literal(true, "يجب الموافقة على البيانات"),
});

export type ReferralState = { ok: boolean; message?: string; number?: string };

export async function submitReferral(
  _state: ReferralState,
  formData: FormData,
): Promise<ReferralState> {
  const clients = formData
    .getAll("client")
    .map((value) => (typeof value === "string" ? value : ""))
    .filter(Boolean)
    .map((raw) => {
      let parsed: Record<string, unknown> = {};
      try {
        parsed = JSON.parse(raw) as Record<string, unknown>;
      } catch {
        parsed = {};
      }
      return {
        clientName: parsed.clientName ?? "",
        clientPhone: parsed.clientPhone ?? "",
        area: parsed.area ?? "",
        district: parsed.district ?? "",
        workplace: parsed.workplace ?? "",
        familySize: parsed.familySize ? Number(parsed.familySize) : undefined,
        housingType: parsed.housingType ?? "",
        services: Array.isArray(parsed.services) ? (parsed.services as string[]) : [],
        note: parsed.note ?? "",
      };
    });

  const parsed = referralSchema.safeParse({
    referrerName: formData.get("referrerName") ?? "",
    referrerPhone: normalizePhone(formData.get("referrerPhone"), formData.get("referrerPhone-local")),
    referrerEmail: formData.get("referrerEmail") ?? "",
    clients,
    consent: formData.get("consent") === "on" || formData.get("consent") === "true",
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const user = await getSessionUser();
  const baseNumber = reference("REF");

  // One row per referred client — the spec asks for every client to be saved.
  const created = [];
  for (const [index, client] of parsed.data.clients.entries()) {
    const number = parsed.data.clients.length > 1
      ? `${baseNumber}-${String(index + 1).padStart(2, "0")}`
      : baseNumber;

    const row = await db.referral.create({
      data: {
        number,
        referrerId: user?.id ?? null,
        referrerName: parsed.data.referrerName,
        referrerPhone: parsed.data.referrerPhone,
        referrerEmail: parsed.data.referrerEmail || null,
        clientName: client.clientName,
        clientPhone: client.clientPhone,
        area: client.area,
        district: client.district,
        workplace: client.workplace || null,
        familySize: client.familySize ?? null,
        housingType: client.housingType,
        services: client.services.filter((service) =>
          (REFERRAL_SERVICES as readonly string[]).includes(service),
        ),
        note: client.note || null,
        status: "new",
        source: "web",
      },
    });
    created.push(row);
  }

  // A copy goes to the company inbox.
  await notifyReferralReceived({
    to: "faturatrahatik@gmail.com",
    number: baseNumber,
    referrerName: parsed.data.referrerName,
    clients: parsed.data.clients.map((client) => ({
      name: client.clientName,
      phone: client.clientPhone,
      area: client.area,
      district: client.district,
      housingType: client.housingType,
      services: client.services,
    })),
  }).catch(() => undefined);

  revalidatePath("/admin/referrals");
  return {
    ok: true,
    number: baseNumber,
    message: `تم استلام ترشيحك بنجاح برقم ${baseNumber}. سنتواصل مع العميل المرشَّح لعرض خدماتنا.`,
  };
}

/** Admin: update a referral status. */
export async function updateReferralStatusAction(formData: FormData) {
  await requireAdmin();
  const id = typeof formData.get("id") === "string" ? String(formData.get("id")) : "";
  const status = typeof formData.get("status") === "string" ? String(formData.get("status")) : "";
  if (!id || !(REFERRAL_STATUSES as readonly string[]).includes(status)) {
    redirect("/admin/referrals?error=status");
  }

  await db.referral.update({ where: { id }, data: { status } });
  revalidatePath("/admin/referrals");
  redirect("/admin/referrals?saved=1");
}
