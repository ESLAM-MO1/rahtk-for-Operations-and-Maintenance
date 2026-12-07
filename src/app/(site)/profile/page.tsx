import type { Metadata } from "next";
import { Download, ExternalLink } from "lucide-react";

export const metadata: Metadata = {
  title: "الملف التعريفي | منظومة راحتك",
  description: "الملف التعريفي الرسمي لمنظومة راحتك — يُعرض هنا مباشرة من ملف PDF المعتمد.",
};

const PDF_URL = "/rahtk-profile.pdf";

export default function ProfilePage() {
  return (
    <div className="mx-auto max-w-6xl px-4 py-8 sm:py-10">
      <header className="mb-5 flex flex-col items-start justify-between gap-4 rounded-xl border border-primary/15 bg-primary/[0.03] px-5 py-5 sm:flex-row sm:items-center">
        <div>
          <h1 className="text-xl font-bold text-foreground sm:text-2xl">الملف التعريفي</h1>
          <p className="mt-1 text-xs text-muted-foreground sm:text-sm">
            منظومة راحتك لخدمات الأعمال — منظومة واحدة | علامة واحدة | وعد واحد: راحتك
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <a
            href={PDF_URL}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 rounded-lg border border-primary/25 bg-background px-4 py-2.5 text-xs font-semibold text-primary transition hover:bg-secondary sm:text-sm"
          >
            <ExternalLink className="size-4" />
            فتح الملف في تبويب جديد
          </a>
          <a
            href={PDF_URL}
            download="rahtk-profile.pdf"
            className="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2.5 text-xs font-semibold text-primary-foreground transition hover:bg-primary/90 sm:text-sm"
          >
            <Download className="size-4" />
            تنزيل PDF
          </a>
        </div>
      </header>

      {/*
        يعرض نفس ملف PDF المعتمد مباشرة داخل الواجهة، وليس نسخة HTML منفصلة،
        حتى يكون المحتوى المعروض مطابقاً تماماً للملف الذي يتم تنزيله.
      */}
      <div className="overflow-hidden rounded-xl border border-border bg-muted/30 shadow-sm">
        <iframe
          src={`${PDF_URL}#view=FitH&toolbar=1&navpanes=0&scrollbar=1`}
          title="الملف التعريفي لمنظومة راحتك"
          className="block h-[68dvh] min-h-[420px] w-full border-0 bg-white sm:h-[78dvh] sm:min-h-[640px]"
        />
      </div>

      <p className="mt-3 text-center text-xs leading-6 text-muted-foreground">
        إذا لم يظهر الملف على هاتفك، استخدم زر «فتح الملف في تبويب جديد» لعرضه في عارض PDF الخاص بجهازك.
      </p>
    </div>
  );
}
