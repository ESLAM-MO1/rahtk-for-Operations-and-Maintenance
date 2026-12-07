import "server-only";
import { db } from "@/lib/db";

export type ReferralRow = {
  id: string;
  number: string;
  referrerName: string;
  referrerPhone: string;
  referrerEmail: string | null;
  clientName: string;
  clientPhone: string;
  area: string;
  district: string;
  street: string | null;
  buildingNumber: string | null;
  postalCode: string | null;
  additionalNumber: string | null;
  shortAddress: string | null;
  workplace: string | null;
  familySize: number | null;
  housingType: string;
  services: string[];
  note: string | null;
  status: string;
  source: string;
  createdAt: Date;
};

export async function adminReferrals(filters?: {
  area?: string;
  housingType?: string;
  service?: string;
  status?: string;
}): Promise<ReferralRow[]> {
  const rows = await db.referral.findMany({
    where: {
      ...(filters?.area ? { area: filters.area } : {}),
      ...(filters?.housingType ? { housingType: filters.housingType } : {}),
      ...(filters?.service ? { services: { has: filters.service } } : {}),
      ...(filters?.status ? { status: filters.status } : {}),
    },
    orderBy: { createdAt: "desc" },
    take: 300,
  });
  return rows;
}

export async function referralSummary() {
  const [total, byStatus] = await Promise.all([
    db.referral.count(),
    db.referral.groupBy({ by: ["status"], _count: { _all: true } }),
  ]);
  return {
    total,
    byStatus: Object.fromEntries(byStatus.map((row) => [row.status, row._count._all])),
  };
}
