"use client";

import { useRef, useState } from "react";
import { Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";
import { sendChatMessageAction } from "@/modules/chat/actions";

export type ChatMessageView = {
  id: string;
  body: string;
  authorRole: string;
  kind: string;
  createdAt: string;
};

function stamp(value: string) {
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "short", timeStyle: "short" }).format(new Date(value));
}

export function ChatThread({
  quoteId,
  quoteNumber,
  messages,
}: {
  quoteId: string;
  quoteNumber: string;
  messages: ChatMessageView[];
}) {
  const [body, setBody] = useState("");
  const [pending, setPending] = useState(false);
  const endRef = useRef<HTMLDivElement>(null);

  async function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const text = body.trim();
    if (!text) return;
    setPending(true);
    const formData = new FormData();
    formData.set("quoteId", quoteId);
    formData.set("body", text);
    // The server action revalidates and redirects; we optimistically clear the box.
    await sendChatMessageAction(formData);
    setBody("");
    setPending(false);
  }

  return (
    <div className="overflow-hidden rounded-2xl border border-border bg-card shadow-sm">
      <div className="max-h-[420px] space-y-4 overflow-y-auto bg-secondary/25 px-5 py-5">
        {messages.length === 0 ? (
          <div className="py-8 text-center">
            <p className="text-sm font-semibold text-foreground/80">لا توجد رسائل بعد</p>
            <p className="mt-1 text-xs text-muted-foreground">
              ابدأ المحادثة مع فريق المبيعات — كل رد يظهر هنا مباشرة.
            </p>
          </div>
        ) : (
          messages.map((message) => {
            const fromAdmin = message.authorRole === "admin";
            const isSystem = message.kind === "system";
            if (isSystem) {
              return (
                <div key={message.id} className="flex justify-center">
                  <p className="rounded-full bg-secondary px-4 py-1.5 text-[11px] text-muted-foreground">
                    {message.body}
                  </p>
                </div>
              );
            }
            return (
              <div key={message.id} className={`flex ${fromAdmin ? "justify-start" : "justify-end"}`}>
                <div
                  className={`max-w-[85%] rounded-2xl px-4 py-3 text-sm leading-7 shadow-sm ${
                    fromAdmin
                      ? "rounded-ss-sm border border-border bg-card"
                      : "rounded-se-sm bg-primary text-primary-foreground"
                  }`}
                >
                  <p className={`mb-1 text-[11px] font-semibold ${fromAdmin ? "text-primary" : "text-primary-foreground/75"}`}>
                    {fromAdmin ? "فريق راحتك" : "أنت"}
                  </p>
                  <p className="whitespace-pre-wrap">{message.body}</p>
                  <p
                    className={`mt-1.5 text-[10px] ${
                      fromAdmin ? "text-muted-foreground" : "text-primary-foreground/60"
                    }`}
                  >
                    {stamp(message.createdAt)}
                  </p>
                </div>
              </div>
            );
          })
        )}
        <div ref={endRef} />
      </div>

      <form onSubmit={handleSubmit} className="flex items-end gap-2 border-t border-border bg-card p-4">
        <Textarea
          value={body}
          onChange={(event) => setBody(event.target.value)}
          rows={2}
          placeholder="اكتب رسالتك لفريق المبيعات..."
          className="min-h-[60px] resize-none"
          aria-label="رسالتك"
        />
        <Button type="submit" size="icon" disabled={pending || !body.trim()} aria-label="إرسال">
          <Send className="size-4" />
        </Button>
      </form>
      <p className="border-t border-border bg-secondary/30 px-4 py-2 text-[11px] text-muted-foreground">
        رقم الطلب: <span dir="ltr">{quoteNumber}</span>
      </p>
    </div>
  );
}
