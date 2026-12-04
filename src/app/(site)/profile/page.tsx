import type { Metadata } from "next";
import { ArrowUpLeft, Download, Mail, MapPin, Phone } from "lucide-react";

export const metadata: Metadata = {
  title: "الملف التعريفي | منظومة راحتك",
  description:
    "الملف التعريفي لمنظومة راحتك لخدمات الأعمال: من نحن، الرسالة، الرؤية، الأهداف، القيم، ومكونات المنظومة.",
};

const platforms = [
  {
    name: "منصة فاتورة راحتك",
    text: "منصة الفواتير الموثوقة للتاجر والعميل. فاتورة واضحة، سعر عادل، وحق محفوظ.",
    logo: "/brand/logo-fatoora.png",
    href: "https://rahtk.sa",
  },
  {
    name: "منصة مزاد راحتك",
    text: "منصة المزادات العادلة والشفافة. بيع وشراء بثقة، من دون وسيط ولا غموض.",
    logo: "/brand/logo-mzadr.png",
    href: "https://mzadr.com",
  },
  {
    name: "منصة إنجاز راحتك",
    text: "منصة الإنجاز والتنفيذ والمتابعة. طلبك منجز، ومتابعتك واضحة، ووقتك محفوظ.",
    logo: "/brand/logo-injaza.png",
    href: "https://injaza.com",
  },
  {
    name: "منصة شحن راحتك",
    text: "منصة الشحن السريع والآمن. شحنتك تصل بثقة، وبمتابعة لحظية.",
    logo: "/brand/logo-shipping.png",
    href: "https://rahtk.net",
  },
  {
    name: "راحتك للتشغيل والصيانة",
    text: "الذراع التشغيلي للمنظومة. تشغيل وصيانة ونظافة بمعايير ثابتة وجودة مضبوطة.",
    logo: "/brand/logo.png",
    href: "/",
  },
];

const apps = [
  {
    name: "تطبيق راحتك للطلبات",
    text: "تطبيق واحد يجمع ثلاثة أدوار:",
    points: [
      "التاجر: يدير طلباته ومبيعاته بسهولة",
      "العميل: يطلب بسهولة ويتابع طلبه لحظة بلحظة",
      "السائق: يستقبل الطلبات وينجزها بوضوح وعدالة",
    ],
    logo: "/brand/logo-shipping.png",
  },
  {
    name: "تطبيق منصات راحتك",
    text: "كل منصات راحتك في تطبيق واحد. فاتورة، مزاد، إنجاز، شحن، تشغيل وصيانة، في مكان واحد.",
    points: [],
    logo: "/brand/logo-fatoora.png",
  },
];

const goals = [
  { label: "هدف تشغيلي:", text: "توحيد جميع الخدمات تحت منظومة واحدة سهلة وواضحة." },
  { label: "هدف تجاري:", text: "تمكين التجار عبر الفاتورة والمزاد والإنجاز، ببيعٍ أسهل وشراءٍ أوثق." },
  { label: "هدف خدمي:", text: "رفع معايير التشغيل والصيانة والشحن، بجودة ثابتة ووقت مضبوط." },
  { label: "هدف تقني:", text: "تطبيق واحد يجمع التاجر والعميل والسائق في تجربة عصرية متكاملة." },
  { label: "هدف معرفي:", text: "تأهيل كوادر وطنية محترفة عبر أكاديمية راحتك، بعلمٍ ومنهجٍ وأخلاق مهنة." },
  { label: "هدف استراتيجي:", text: "بناء علامة سعودية واحدة قوية، تُسجّل وتُحمى وتُدار باحتراف." },
];

const values = [
  { label: "الراحة أولاً:", text: "كل قرار نأخذه يُقاس بسؤال واحد: هل يريح العميل؟" },
  { label: "الأمانة والصدق:", text: "وعدنا التزام، وكلمتنا عهد، وفاتورتنا شفافة." },
  { label: "الجودة والإتقان:", text: "لا نقبل بالجيد إذا كان بإمكاننا تقديم الأفضل." },
  { label: "العدل والشفافية:", text: "سعرٌ واضح، وخدمةٌ واضحة، وحقٌ محفوظ للجميع." },
  { label: "التكامل والوحدة:", text: "منظومة واحدة، فريق واحد، هدف واحد." },
  { label: "الاحترام والإنسانية:", text: "نخدم الناس بأدبٍ واحترام، قبل أن نخدمهم بخدمة." },
  { label: "التطوير المستمر:", text: "نتعلم كل يوم، ونُحسّن كل يوم، ونبني للمستقبل." },
];

const distinctions = [
  {
    title: "التشغيل يشمل كل شيء",
    text: "منظومتنا مصممة لتُدير العملية كاملة، من الطلب إلى التنفيذ إلى المتابعة، دون تشتت ولا وسيط ولا فوضى.",
  },
  {
    title: "التوحيد الكامل",
    text: "علامة واحدة، نظام واحد، فريق واحد. وهذا ما يمنح العميل ثقة أكبر، وسعراً أوضح، وتجربة أريح.",
  },
  {
    title: "التأصيل قبل التوسع",
    text: "لم نبدأ من العشوائية، بل من تأصيلٍ منهجي: اسمٌ موحد، فئاتٌ مسجلة، هويةٌ محمية، وبناءٌ مؤسسي يضمن الاستمرار والموثوقية.",
  },
];

const components = [
  "منصة فاتورة راحتك",
  "منصة مزاد راحتك",
  "منصة إنجاز راحتك",
  "منصة شحن راحتك",
  "راحتك للتشغيل والصيانة",
  "تطبيق راحتك للطلبات - تاجر / عميل / سائق",
  "تطبيق منصات راحتك",
  "أكاديمية راحتك",
];

function Section({ id, title, children }: { id: string; title: string; children: React.ReactNode }) {
  return (
    <section id={id} className="scroll-mt-24 border-t border-border pt-10">
      <h2 className="text-xl font-bold text-foreground">{title}</h2>
      <div className="mt-4 space-y-4 text-sm leading-8 text-muted-foreground">{children}</div>
    </section>
  );
}

function PlatformCard({ item }: { item: (typeof platforms)[number] }) {
  return (
    <article className="flex flex-wrap items-start gap-4 rounded-xl border border-border bg-card p-5">
      {/* eslint-disable-next-line @next/next/no-img-element */}
      <img src={item.logo} alt={item.name} className="size-12 shrink-0 rounded-lg object-contain" />
      <div className="min-w-0 flex-1">
        <h3 className="text-base font-bold text-foreground">{item.name}</h3>
        <p className="mt-1 text-xs leading-7 text-muted-foreground">{item.text}</p>
        <a
          href={item.href}
          target={item.href.startsWith("http") ? "_blank" : undefined}
          rel={item.href.startsWith("http") ? "noopener noreferrer" : undefined}
          className="mt-3 inline-flex items-center gap-1 text-xs font-semibold text-primary hover:underline"
        >
          زيارة الموقع
          <ArrowUpLeft className="size-3.5" />
        </a>
      </div>
    </article>
  );
}

export default function ProfilePage() {
  return (
    <div className="mx-auto max-w-4xl space-y-10 px-4 py-12">
      <style>{`
        @media print {
          .no-print { display: none !important; }
          body { background: #ffffff !important; }
          a { color: inherit !important; text-decoration: none !important; }
          section { break-inside: avoid; }
        }
      `}</style>

      <header className="rounded-2xl border border-primary/20 bg-primary/[0.03] p-7 text-center sm:p-10">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src="/brand/logo.png" alt="راحتك" className="mx-auto h-20 w-20 object-contain" />
        <p className="mt-5 text-xs font-semibold tracking-wide text-primary">منظومة راحتك لخدمات الأعمال</p>
        <h1 className="mt-2 text-3xl font-bold leading-tight text-foreground sm:text-4xl">الملف التعريفي</h1>
        <p className="mt-3 text-sm font-semibold text-muted-foreground">
          منظومة واحدة | علامة واحدة | وعد واحد: راحتك
        </p>
        <a
          href="/rahtk-profile.pdf"
          download="rahtk-profile.pdf"
          className="no-print mt-6 inline-flex items-center gap-2 rounded-lg bg-primary px-5 py-2.5 text-sm font-semibold text-primary-foreground transition hover:bg-primary/90"
        >
          <Download className="size-4" />
          تنزيل الملف التعريفي PDF
        </a>
      </header>

      <Section id="about" title="من نحن">
        <p>
          منظومة <strong className="text-foreground">راحتك</strong> هي منظومة سعودية حديثة، بُنيت على منهجٍ واضح،
          وتأصيلٍ مؤسسي راسخ، ورؤيةٍ عصرية متكاملة.
        </p>
        <p>
          نحن منظومة تجمع بين المنصات الرقمية، والتشغيل والصيانة، والشحن، والتطبيقات الذكية، والتدريب والتأهيل،
          تحت علامة تجارية واحدة، ونظامٍ واحد، وهويةٍ واحدة.
        </p>
        <p>
          نؤمن أن الراحة ليست شعارًا يُقال، بل منظومة تُبنى بإتقان، وتُدار بمنهجية، وتُقاس بثقة العميل ورضاه.
        </p>
      </Section>

      <Section id="message" title="الرسالة">
        <p>
          أن نُقدّم منظومة متكاملة، موثوقة، عادلة، وشفافة، تُيسّر على التاجر والعميل والسائق أعمالهم اليومية،
          وترفع جودة التشغيل والصيانة والشحن، وتُعيد تعريف معنى الخدمة في المملكة، بأن تكون الراحة هي النتيجة
          الطبيعية لعملٍ مُتقن.
        </p>
        <p>رسالتنا أخلاقية قبل أن تكون تجارية: نلتزم بالصدق في الوعد، والعدل في السعر، والجودة في التنفيذ، والاحترام في التعامل.</p>
      </Section>

      <Section id="vision" title="الرؤية">
        <p>
          أن تكون <strong className="text-foreground">راحتك</strong> المنظومة الأولى والأوثق في المملكة، التي يجد فيها
          العميل كل ما يحتاجه في مكانٍ واحد، وأن تصبح راحتك مرجعًا في التكامل والاحتراف والحوكمة، ونموذجًا سعوديًا
          يُحتذى به في بناء المنظومات الحديثة.
        </p>
        <p>نطمح أن يتحوّل اسم <strong className="text-foreground">راحتك</strong> إلى معنى: إذا ذُكرت الراحة، ذُكرت راحتك.</p>
      </Section>

      <Section id="goals" title="الهدف">
        <ul className="space-y-2">
          {goals.map((goal) => (
            <li key={goal.label}>
              <strong className="text-foreground">{goal.label}</strong> {goal.text}
            </li>
          ))}
        </ul>
      </Section>

      <Section id="values" title="القيم">
        <ul className="space-y-2">
          {values.map((value) => (
            <li key={value.label}>
              <strong className="text-foreground">{value.label}</strong> {value.text}
            </li>
          ))}
        </ul>
      </Section>

      <Section id="distinction" title="التميز">
        <p>
          ما يميز راحتك ليس تعدد خدماتها فقط، بل وحدة منهجها. نحن لسنا منصة واحدة، ولسنا شركة شحن فقط، ولسنا جهة
          تشغيل فقط. نحن <strong className="text-foreground">المنظومة الوحيدة</strong> التي تجمع في هوية واحدة:
        </p>
        <p className="font-semibold text-foreground">منصة + تشغيل + صيانة + شحن + تطبيق + أكاديمية</p>
        <ol className="space-y-3">
          {distinctions.map((item, index) => (
            <li key={item.title}>
              <strong className="text-foreground">
                {index + 1}. {item.title}
              </strong>
              <br />
              {item.text}
            </li>
          ))}
        </ol>
        <p className="font-semibold text-foreground">خلاصة تميزنا: في راحتك، لا نشتري راحتك بالكلام، بل نبنيها بالنظام.</p>
      </Section>

      <Section id="components" title="مكونات المنظومة">
        <ul className="grid gap-2 sm:grid-cols-2">
          {components.map((item) => (
            <li key={item} className="rounded-lg border border-border bg-card px-4 py-2.5 text-foreground">
              {item}
            </li>
          ))}
        </ul>
      </Section>

      <Section id="platforms" title="منصات راحتك">
        <div className="grid gap-3">
          {platforms.map((item) => (
            <PlatformCard key={item.name} item={item} />
          ))}
        </div>
      </Section>

      <Section id="apps" title="تطبيقات راحتك">
        <div className="grid gap-3">
          {apps.map((app) => (
            <article key={app.name} className="flex flex-wrap items-start gap-4 rounded-xl border border-border bg-card p-5">
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src={app.logo} alt={app.name} className="size-12 shrink-0 rounded-lg object-contain" />
              <div className="min-w-0 flex-1">
                <h3 className="text-base font-bold text-foreground">{app.name}</h3>
                <p className="mt-1 text-xs leading-7 text-muted-foreground">{app.text}</p>
                {app.points.length > 0 ? (
                  <ul className="mt-2 space-y-1 text-xs leading-7 text-muted-foreground">
                    {app.points.map((point) => (
                      <li key={point}>{point}</li>
                    ))}
                  </ul>
                ) : null}
                <span className="mt-3 inline-flex rounded-md bg-secondary px-3 py-1.5 text-[11px] font-semibold text-muted-foreground">
                  رابط التحميل قريباً
                </span>
              </div>
            </article>
          ))}
        </div>
      </Section>

      <Section id="academy" title="أكاديمية راحتك">
        <div className="flex flex-wrap items-start gap-4 rounded-xl border border-border bg-card p-5">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/brand/logo-academy.png" alt="أكاديمية راحتك" className="size-12 shrink-0 rounded-lg object-contain" />
          <div className="min-w-0 flex-1">
            <p>
              أكاديمية راحتك هي الذراع المعرفي للمنظومة. نؤهل كوادر وطنية محترفة بعلمٍ ومنهجٍ وأخلاق مهنة، في
              مجالات التشغيل والصيانة والشحن وخدمة العملاء والمنصات الرقمية. هدف الأكاديمية: أن يخرج المتدرب جاهزاً
              للعمل، واثقاً، ومحترفاً.
            </p>
            <a
              href="https://mithaqd.com"
              target="_blank"
              rel="noopener noreferrer"
              className="mt-3 inline-flex items-center gap-1 text-xs font-semibold text-primary hover:underline"
            >
              زيارة موقع الأكاديمية
              <ArrowUpLeft className="size-3.5" />
            </a>
          </div>
        </div>
      </Section>

      <Section id="identity" title="الهوية والعلامات التجارية">
        <p>
          <strong className="text-foreground">العلامة الأم:</strong> راحتك
        </p>
        <p>
          <strong className="text-foreground">العلامة الخدمية:</strong> راحتك للتشغيل والصيانة
        </p>
        <p>
          <strong className="text-foreground">العلامات الفرعية:</strong> فاتورة راحتك - مزاد راحتك - إنجاز راحتك -
          شحن راحتك - أكاديمية راحتك
        </p>
      </Section>

      <Section id="links" title="روابط المواقع والتطبيقات">
        <ul className="divide-y divide-border rounded-xl border border-border bg-card">
          {platforms.map((item) => (
            <li key={item.name} className="flex flex-wrap items-center justify-between gap-3 px-4 py-3">
              <span className="flex items-center gap-3">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={item.logo} alt="" className="size-7 rounded object-contain" />
                <span className="text-foreground">{item.name}</span>
              </span>
              <a href={item.href} className="text-xs font-semibold text-primary hover:underline">
                زيارة الموقع
              </a>
            </li>
          ))}
          <li className="flex flex-wrap items-center justify-between gap-3 px-4 py-3">
            <span className="flex items-center gap-3">
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src="/brand/logo-academy.png" alt="" className="size-7 rounded object-contain" />
              <span className="text-foreground">أكاديمية راحتك</span>
            </span>
            <a href="https://mithaqd.com" className="text-xs font-semibold text-primary hover:underline">
              زيارة الموقع
            </a>
          </li>
          {apps.map((app) => (
            <li key={app.name} className="flex flex-wrap items-center justify-between gap-3 px-4 py-3">
              <span className="flex items-center gap-3">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={app.logo} alt="" className="size-7 rounded object-contain" />
                <span className="text-foreground">{app.name}</span>
              </span>
              <span className="text-xs text-muted-foreground">رابط التحميل قريباً</span>
            </li>
          ))}
        </ul>
      </Section>

      <Section id="contact" title="تواصل معنا">
        <p className="font-semibold text-foreground">منظومة راحتك لخدمات الأعمال</p>
        <p className="font-semibold text-foreground">راحتك للتشغيل والصيانة</p>
        <ul className="space-y-2">
          <li className="flex items-center gap-2">
            <ArrowUpLeft className="size-4 text-primary" />
            الموقع الإلكتروني:{" "}
            <a href="https://rahtk.sa" className="text-primary hover:underline">
              rahtk.sa
            </a>
          </li>
          <li className="flex items-center gap-2">
            <Mail className="size-4 text-primary" />
            البريد الإلكتروني: info@rahtk.sa
          </li>
          <li className="flex items-center gap-2">
            <Phone className="size-4 text-primary" />
            رقم التواصل / واتساب: 0555555555
          </li>
          <li className="flex items-center gap-2">
            <MapPin className="size-4 text-primary" />
            المقر: المملكة العربية السعودية - الرياض
          </li>
          <li className="text-muted-foreground">منصة X / انستقرام / لينكدإن / تيك توك: قريباً</li>
        </ul>
      </Section>

      <p className="border-t border-border pt-8 text-center text-sm font-bold text-primary">
        راحتك... منظومة واحدة، علامة واحدة، وعد واحد: راحتك
      </p>
    </div>
  );
}
