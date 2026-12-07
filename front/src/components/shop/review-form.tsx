"use client";

import { useActionState, useState } from "react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field } from "@/components/forms/field";
import { submitReview, type ReviewState } from "@/modules/reviews/actions";
import { cn } from "@/lib/utils";

const initial: ReviewState = { ok: false };

export function ReviewForm({ productId, productSlug, defaultName }: { productId: string; productSlug: string; defaultName: string }) {
  const [state, action, pending] = useActionState(submitReview, initial);
  const [rating, setRating] = useState(5);

  if (state.ok) {
    return <p className="border bg-secondary/40 p-4 text-sm text-muted-foreground">{state.message}</p>;
  }

  return (
    <form action={action} className="space-y-4 border bg-card p-5">
      <input type="hidden" name="productId" value={productId} />
      <input type="hidden" name="productSlug" value={productSlug} />
      <input type="hidden" name="rating" value={rating} />

      <div className="space-y-2">
        <p className="text-sm">تقييمك</p>
        <div className="flex gap-1">
          {[1, 2, 3, 4, 5].map((value) => (
            <button
              key={value}
              type="button"
              aria-label={`${value} من 5`}
              onClick={() => setRating(value)}
              className={cn("text-xl leading-none transition-colors", value <= rating ? "text-gold" : "text-muted-foreground/40")}
            >
              ★
            </button>
          ))}
        </div>
      </div>

      <Field label="اسمك" htmlFor="review-name">
        <Input id="review-name" name="name" defaultValue={defaultName} required />
      </Field>
      <Field label="تعليقك" htmlFor="review-text" hint="اختياري">
        <Textarea id="review-text" name="text" rows={3} />
      </Field>

      {state.message ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{state.message}</p>
      ) : null}

      <Button type="submit" disabled={pending}>
        {pending ? "جاري الإرسال..." : "أرسل التقييم"}
      </Button>
      <p className="text-xs text-muted-foreground">التقييمات تظهر بعد مراجعة الفريق.</p>
    </form>
  );
}
