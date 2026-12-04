"use client";

import { useState } from "react";
import { FileSignature, MessagesSquare, Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { AdminContractForm } from "@/components/admin/admin-contract-form";
import { adminSendChatMessageAction } from "@/modules/chat/actions";
import type { ContractData } from "@/lib/contract-template";
import type { NationalAddress } from "@/lib/national-address";

export type AdminChatMessage = {
  id: string;
  body: string;
  authorRole: string;
  kind: string;
  createdAt: string;
};

export function AdminConversation({
  quoteId,
  quoteNumber,
  contactName,
  phone,
  email,
  entityType,
  entityName,
  address,
  addressDefaults,
  messages,
  contractData,
}: {
  quoteId: string;
  quoteNumber: string;
  contactName: string;
  phone: string;
  email: string;
  entityType: string;
  entityName: string;
  address: string;
  addressDefaults?: Partial<NationalAddress>;
  messages: AdminChatMessage[];
  contractData?: Partial<ContractData>;
}) {
  const [body, setBody] = useState("");
  const [pending, setPending] = useState(false);
  const [showContract, setShowContract] = useState(true);

  async function handleSend(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const text = body.trim();
    if (!text) return;
    setPending(true);
    const formData = new FormData();
    formData.set("quoteId", quoteId);
    formData.set("body", text);
    await adminSendChatMessageAction(formData);
    setBody("");
    setPending(false);
  }

  return (
    <div className="space-y-4 rounded-xl border border-border bg-secondary/25 p-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <p className="flex items-center gap-2 text-sm font-bold">
          <MessagesSquare className="size-4 text-primary" strokeWidth={1.8} />
          المحادثة مع العميل
          <span dir="ltr" className="text-xs font-normal text-muted-foreground">
            {quoteNumber}
          </span>
        </p>
        <Button
          type="button"
          size="sm"
          variant={showContract ? "default" : "outline"}
          onClick={() => setShowContract((value) => !value)}
        >
          <FileSignature className="size-4" />
          {showContract ? "إخفاء نموذج العقد" : "فتح نموذج العقد"}
        </Button>
      </div>

      {/* ── الرسائل ─────────────────────────────────────────────── */}
      <div className="max-h-[320px] space-y-3 overflow-y-auto rounded-lg border border-border bg-card px-3 py-3">
        {messages.length === 0 ? (
          <p className="py-6 text-center text-xs text-muted-foreground">
            لا توجد رسائل بعد — اكتب أول رسالة للعميل.
          </p>
        ) : (
          messages.map((message) => {
            const fromAdmin = message.authorRole === "admin";
            if (message.kind === "system") {
              return (
                <p key={message.id} className="text-center text-[11px] text-muted-foreground">
                  {message.body}
                </p>
              );
            }
            return (
              <div key={message.id} className={`flex ${fromAdmin ? "justify-start" : "justify-end"}`}>
                <div
                  className={`max-w-[85%] rounded-xl px-3 py-2 text-[13px] leading-6 ${
                    fromAdmin ? "bg-primary/10 text-foreground" : "bg-card border border-border"
                  }`}
                >
                  <p className="mb-0.5 text-[10px] font-semibold text-muted-foreground">
                    {fromAdmin ? "أنت (الإدارة)" : contactName}
                  </p>
                  <p className="whitespace-pre-wrap">{message.body}</p>
                </div>
              </div>
            );
          })
        )}
      </div>

      {/* ── إرسال رسالة ─────────────────────────────────────────── */}
      <form onSubmit={handleSend} className="flex items-end gap-2">
        <Textarea
          value={body}
          onChange={(event) => setBody(event.target.value)}
          rows={2}
          placeholder="اكتب ردك للعميل..."
          className="min-h-[56px] resize-none"
          aria-label="ردك للعميل"
        />
        <Button type="submit" size="icon" disabled={pending || !body.trim()} aria-label="إرسال">
          <Send className="size-4" />
        </Button>
      </form>

      {/* ── نموذج العقد ────────────────────────────────────────── */}
      {showContract ? (
        <div className="rounded-lg border border-border bg-card p-4">
          <AdminContractForm
            quoteId={quoteId}
            quoteNumber={quoteNumber}
            contactName={contactName}
            phone={phone}
            email={email}
            entityType={entityType}
            entityName={entityName}
            address={address}
            addressDefaults={addressDefaults}
            initial={contractData}
          />
        </div>
      ) : null}
    </div>
  );
}
