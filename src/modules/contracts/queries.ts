import "server-only";
import { db } from "@/lib/db";

export type ContractRow = {
  id: string;
  quoteId: string;
  number: string;
  status: string;
  template: string;
  data: unknown;
  clientName: string | null;
  clientEmail: string | null;
  phone: string | null;
  entityType: string | null;
  entityName: string | null;
  sentAt: Date | null;
  agreedAt: Date | null;
  createdAt: Date;
};

export async function listContracts(quoteId: string): Promise<ContractRow[]> {
  return db.contract.findMany({
    where: { quoteId },
    orderBy: { createdAt: "desc" },
  });
}

export async function getContractByNumber(number: string): Promise<ContractRow | null> {
  return db.contract.findUnique({ where: { number } });
}

export async function getContractByQuote(quoteId: string): Promise<ContractRow | null> {
  return db.contract.findUnique({ where: { quoteId } });
}

export async function adminContracts(): Promise<
  (ContractRow & { quoteNumber: string; contactName: string })[]
> {
  const rows = await db.contract.findMany({
    orderBy: { createdAt: "desc" },
    include: { quote: { select: { number: true, contactName: true } } },
  });
  return rows.map((row) => ({
    ...row,
    quoteNumber: row.quote.number,
    contactName: row.quote.contactName,
  }));
}
