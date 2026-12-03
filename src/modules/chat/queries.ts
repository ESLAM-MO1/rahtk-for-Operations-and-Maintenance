import "server-only";
import { db } from "@/lib/db";

export type ChatRow = {
  id: string;
  quoteId: string;
  authorRole: string;
  body: string;
  kind: string;
  createdAt: Date;
  authorName: string | null;
};

export async function listChatMessages(quoteId: string): Promise<ChatRow[]> {
  const rows = await db.chatMessage.findMany({
    where: { quoteId },
    orderBy: { createdAt: "asc" },
    include: { user: { select: { name: true } } },
  });
  return rows.map((row) => ({
    id: row.id,
    quoteId: row.quoteId,
    authorRole: row.authorRole,
    body: row.body,
    kind: row.kind,
    createdAt: row.createdAt,
    authorName: row.user?.name ?? null,
  }));
}

export async function adminConversations(): Promise<
  { quoteId: string; number: string; contactName: string; phone: string; lastBody: string; lastAt: Date; count: number }[]
> {
  const messages = await db.chatMessage.findMany({
    orderBy: { createdAt: "desc" },
    take: 200,
    include: { quote: { select: { id: true, number: true, contactName: true, phone: true } } },
  });

  const seen = new Map<string, { quoteId: string; number: string; contactName: string; phone: string; lastBody: string; lastAt: Date; count: number }>();
  for (const message of messages) {
    const existing = seen.get(message.quoteId);
    if (existing) {
      existing.count += 1;
      continue;
    }
    seen.set(message.quoteId, {
      quoteId: message.quote.id,
      number: message.quote.number,
      contactName: message.quote.contactName,
      phone: message.quote.phone,
      lastBody: message.body,
      lastAt: message.createdAt,
      count: 1,
    });
  }
  return [...seen.values()].sort((a, b) => b.lastAt.getTime() - a.lastAt.getTime());
}
