"use client";

import { useActionState } from "react";
import { CheckCircle2, Mail, Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { subscribeNewsletter, type NewsletterState } from "@/modules/newsletter/actions";

const initial: NewsletterState = { ok: false };

export function NewsletterForm({ source = "footer" }: { source?: string }) {
  const [state, action, pending] = useActionState(subscribeNewsletter, initial);

  if (state.ok) {
    return (
      <div className="flex items-start gap-3 rounded-lg border border-primary/25 bg-primary/5 px-4 py-3">
        <CheckCircle2 className="mt-0.5 size-5 shrink-0 text-primary" strokeWidth={1.8} />
        <p className="text-sm text-foreground/85">{state.message}</p>
      </div>
    );
  }

  return (
    <form action={action} className="space-y-2">
      <input type="hidden" name="source" value={source} />
      <div className="flex flex-col gap-2 sm:flex-row">
        <div className="relative flex-1">
          <Mail className="pointer-events-none absolute start-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground" />
          <Input
            type="email"
            name="email"
            required
            placeholder="بريدك الإلكتروني"
            dir="ltr"
            className="ps-9"
            aria-label="بريدك الإلكتروني"
          />
        </div>
        <Button type="submit" disabled={pending} className="shrink-0">
          <Send className="size-4" />
          {pending ? "جاري التسجيل..." : "اشترك"}
        </Button>
      </div>
      {state.message ? <p className="text-xs text-destructive">{state.message}</p> : null}
    </form>
  );
}
