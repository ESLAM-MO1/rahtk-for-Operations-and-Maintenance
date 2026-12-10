"use client";

import { useState } from "react";
import { Input } from "@/components/ui/input";
import { Field } from "@/components/forms/field";

// Mirrors the server slug rule so the preview matches what gets saved.
function toSlug(value: string) {
  return value
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9-]+/g, "-")
    .replace(/^-+|-+$/g, "");
}

export function SlugField({ initial = "" }: { initial?: string }) {
  const [slug, setSlug] = useState(initial);

  return (
    <Field
      label="الرابط (slug)"
      htmlFor="slug"
      hint="يتولد تلقائياً من الاسم الإنجليزي؛ عدّله فقط لو احتجت رابطاً مختلفاً"
    >
      <Input
        id="slug"
        name="slug"
        dir="ltr"
        value={slug}
        onChange={(event) => setSlug(toSlug(event.target.value))}
        placeholder="soap-liquid-oud"
      />
    </Field>
  );
}
