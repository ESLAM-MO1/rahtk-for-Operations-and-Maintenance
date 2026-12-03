"use client";

import { useActionState, useState } from "react";
import { CheckCircle2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field } from "@/components/forms/field";
import { submitSiteReview, type ReviewState } from "@/modules/reviews/actions";
import { cn } from "@/lib/utils";

const initial: ReviewState = { ok: false };

export function SiteReviewForm({ defaultName }: { defaultName: string }) {
  const [state, action, pending] = useActionState(submitSiteReview, initial);
  const [rating, setRating] = useState(5);

  if (state.ok) {
    return (
      <div className="flex items-center justify-center gap-2 rounded-xl border border-primary/20 bg-primary/5 px-5 py-6 text-sm font-medium text-primary">
        <CheckCircle2 className="size-5" />
        {state.message}
      </div>
    );
  }

  return (
    <form action={action} className="rounded-2xl border border-border bg-card p-6 shadow-sm sm:p-8">
      <div className="mb-5 text-center">
        <p className="text-base font-semibold">شاركنا رأيك</p>
        <p className="mt-1 text-xs text-muted-foreground">رأيك يظهر هنا مباشرة بعد إرساله</p>
      </div>

      <input type="hidden" name="rating" value={rating} />

      <div className="mx-auto mb-5 flex w-fit flex-col items-center gap-2">
        <div dir="ltr" className="flex gap-1">
          {[1, 2, 3, 4, 5].map((value) => (
            <button
              key={value}
              type="button"
              aria-label={`${value} من 5 نجوم`}
              onClick={() => setRating(value)}
              className={cn(
                "text-3xl leading-none transition-transform hover:scale-110",
                value <= rating ? "text-gold" : "text-muted-foreground/25",
              )}
            >
              ★
            </button>
          ))}
        </div>
        <span className="text-xs text-muted-foreground">{rating} من 5</span>
      </div>

      <div className="grid gap-4 sm:grid-cols-[220px_1fr]">
        <Field label="اسمك" htmlFor="site-review-name">
          <Input id="site-review-name" name="name" defaultValue={defaultName} required minLength={2} maxLength={60} />
        </Field>
        <Field label="رأيك" htmlFor="site-review-text">
          <Textarea id="site-review-text" name="text" rows={2} required minLength={5} maxLength={500} placeholder="كيف كانت تجربتك مع راحتك؟" />
        </Field>
      </div>

      {state.message ? (
        <p className="mt-4 border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{state.message}</p>
      ) : null}

      <div className="mt-5 flex justify-center">
        <Button type="submit" disabled={pending} className="px-8">
          {pending ? "جاري الإرسال..." : "أرسل رأيك"}
        </Button>
      </div>
    </form>
  );
}
