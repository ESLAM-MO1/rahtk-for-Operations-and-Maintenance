import {
  CONTRACT_DURATIONS,
  CONTRACT_PAYMENT_METHODS,
  CONTRACT_SERVICE_TYPES,
  CONTRACT_SERVICE_LABELS,
  CONTRACT_SETTLEMENT_METHODS,
  CONTRACT_WARRANTY_OPTIONS,
  ENTITY_LABELS,
  type EntityType,
} from "@/lib/labels";

export type ContractData = {
  // الطرف الأول
  firstPartyCr: string;
  firstPartyAddress: string;
  /** Seven-field Saudi National Address, rendered as labelled lines. */
  firstPartyNationalAddress?: string;
  firstPartyEmail: string;
  firstPartyRep: string;
  // الطرف الثاني
  clientName: string;
  entityType: string;
  entityName: string;
  crNumber: string;
  address: string;
  /** Seven-field Saudi National Address, rendered as labelled lines. */
  clientNationalAddress?: string;
  phone: string;
  email: string;
  rep: string;
  // العقد
  duration: string;
  startDate: string;
  endDate: string;
  services: string[];
  contractValue: string;
  paymentMethod: string;
  settlementMethod: string;
  responseHours: string;
  warrantyDays: string;
  notes: string;
};

export const emptyContractData: ContractData = {
  firstPartyCr: "",
  firstPartyAddress: "الرياض، المملكة العربية السعودية",
  firstPartyEmail: "faturatrahatik@gmail.com",
  firstPartyRep: "",
  clientName: "",
  entityType: "company",
  entityName: "",
  crNumber: "",
  address: "",
  phone: "",
  email: "",
  rep: "",
  duration: "12m",
  startDate: "",
  endDate: "",
  services: [],
  contractValue: "",
  paymentMethod: "monthly",
  settlementMethod: "transfer",
  responseHours: "2",
  warrantyDays: "30",
  notes: "",
};

function labelOf(list: readonly { value: string; label: string }[], value: string, fallback = "—") {
  return list.find((item) => item.value === value)?.label ?? fallback;
}

function durationLabel(value: string) {
  return labelOf(CONTRACT_DURATIONS, value);
}

function paymentLabel(value: string) {
  return labelOf(CONTRACT_PAYMENT_METHODS, value);
}

function settlementLabel(value: string) {
  return labelOf(CONTRACT_SETTLEMENT_METHODS, value);
}

function warrantyLabel(value: string) {
  return labelOf(CONTRACT_WARRANTY_OPTIONS, value);
}

function entityLabel(value: string) {
  return ENTITY_LABELS[value as EntityType] ?? value;
}

/**
 * The national address is stored as "label: value" parts joined by " · ".
 * In the printed contract every one of the 7 fields gets its own line.
 */
function addressLines(value: string | undefined, fallback: string): string {
  if (!value || value === "—") return `العنوان: ${fallback}`;
  return value
    .split(" · ")
    .map((line) => line.trim())
    .filter(Boolean)
    .join("\n");
}

function servicesText(values: string[]) {
  if (!values.length) return "—";
  return values.map((value) => CONTRACT_SERVICE_LABELS[value] ?? value).join(" / ");
}

/** Plain-text contract body — used for the printable view and for e-mail attachments. */
export function renderContractText(data: ContractData): string {
  const services = data.services.length ? data.services : [];
  const serviceBlocks: string[] = [];

  if (services.includes("maintenance") || services.includes("all")) {
    serviceBlocks.push(
      "أولاً: خدمات التشغيل والصيانة",
      "• صيانة دورية وطارئة — كهرباء، سباكة، تكييف، أجهزة.",
      "• تشغيل يومي للمرافق والمباني.",
      "• إصلاحات وتركيبات ومتابعة الأنظمة.",
    );
  }
  if (services.includes("supply") || services.includes("all")) {
    serviceBlocks.push(
      "ثانياً: توريد منتجات النظافة",
      "• توريد منتجات نظافة وتعقيم ومستلزمات نظافة للمباني والمرافق.",
      "• توريد معقمات، منظفات أرضيات، معطرات، مناديل، أكياس نفايات، أدوات نظافة.",
      "• توريد حسب الطلب الشهري أو الدوري أو لمرة واحدة.",
      "• المنتجات أصلية ومطابقة للمواصفات الصحية المعتمدة في المملكة.",
      "• يتم الاتفاق على قائمة المنتجات والكميات والأسعار في ملحق التوريد.",
    );
  }
  if (services.includes("general") || services.includes("both") || services.includes("all")) {
    serviceBlocks.push(
      "ثالثاً: خدمات النظافة — التنظيف العام",
      "• تنظيف يومي / أسبوعي / شهري للمنازل والمكاتب والمرافق.",
      "• تنظيف الأرضيات، الجدران، النوافذ، الأبواب، الأثاث.",
      "• تنظيف دورات المياه والمطابخ وتعقيمها.",
      "• تنظيف الممرات والسلالم والمواقف والمداخل.",
      "• جمع النفايات والتخلص منها بطريقة صحية.",
      "• تعطير وتعقيم الأماكن بعد التنظيف.",
    );
  }
  if (services.includes("special") || services.includes("both") || services.includes("all")) {
    serviceBlocks.push(
      "رابعاً: خدمات النظافة — التنظيف الخاص",
      "• تنظيف عميق بعد البناء أو بعد الترميم أو قبل الانتقال.",
      "• تنظيف وتعقيم شامل للمستشفيات والعيادات وغرف العمليات حسب المعايير الصحية.",
      "• تنظيف السجاد والموكيت والكنب والستائر بالبخار.",
      "• تنظيف الواجهات الزجاجية والحجرية.",
      "• تنظيف الخزانات والمسابح.",
      "• تنظيف وتعقيم المدارس والفصول والمختبرات.",
      "• تنظيف البنوك والفروع وأجهزة الصراف مع الحفاظ على السرية.",
      "• تنظيف بعد المناسبات والفعاليات.",
      "• تنظيف المطاعم والمطابخ المركزية وتعقيمها.",
    );
  }
  if (!serviceBlocks.length) {
    serviceBlocks.push("يتم تحديد نطاق الخدمات في ملحق خاص يتفق عليه الطرفان كتابة.");
  }

  const serviceByCategory = entityLabel(data.entityType);

  return `عقد اتفاقية خدمات تشغيل وصيانة وتوريد منتجات النظافة والنظافة العامة والخاصة

بين:

الطرف الأول: شركة راحتك للتشغيل والصيانة
السجل التجاري: ${data.firstPartyCr || "[................]"}
${addressLines(data.firstPartyNationalAddress, data.firstPartyAddress || "الرياض، المملكة العربية السعودية")}
البريد الإلكتروني: ${data.firstPartyEmail || "faturatrahatik@gmail.com"}
ويمثلها: ${data.firstPartyRep || "[اسم المفوض - الصفة]"}

الطرف الثاني (العميل):
الاسم: ${data.clientName || "[يتم تعبئته تلقائيا من النموذج]"}
نوع الجهة: ${serviceByCategory}${data.entityName ? ` — ${data.entityName}` : ""}
رقم الهوية / السجل التجاري: ${data.crNumber || "[................]"}
${addressLines(data.clientNationalAddress, data.address || "[................]")}
رقم الجوال: ${data.phone || "[................]"}
البريد الإلكتروني: ${data.email || "[................]"}
ممثل الجهة: ${data.rep || "[................]"}

تم الاتفاق بين الطرفين على ما يلي:

المادة الأولى: التعريفات
تشمل خدمات هذا العقد: التشغيل والصيانة، توريد منتجات النظافة، خدمات النظافة العامة والخاصة، والخدمات الأخرى المتفق عليها، وتشمل الصيانة الدورية والطارئة، التشغيل اليومي، الإصلاحات، متابعة الأنظمة الكهربائية والسباكة والتكييف والأجهزة، وتوريد مواد ومنتجات النظافة والتعقيم، وأعمال التنظيف العام والخاص.

المادة الثانية: نطاق الخدمات
يقدم الطرف الأول للطرف الثاني الخدمات التالية حسب ما يختاره العميل في نموذج الموقع:

${serviceBlocks.join("\n")}

أحكام النظافة:
• يتم تحديد جدول التنظيف وعدد العمال وساعات العمل في ملحق الخدمة.
• يستخدم الطرف الأول مواد تنظيف وتعقيم آمنة ومعتمدة.
• في حال عدم رضا العميل عن جودة التنظيف يتم إعادة التنظيف مجانا خلال 24 ساعة من تقديم الملاحظة.

خدمات أخرى:
أي خدمات إضافية يتم الاتفاق عليها كتابة بين الطرفين وتضاف كملحق لهذا العقد.

حسب فئة العميل (${serviceByCategory}): ${categoryClause(data.entityType)}

المادة الثالثة: مدة العقد
مدة هذا العقد ${durationLabel(data.duration)} تبدأ من تاريخ: ${data.startDate || "[..../..../....]"} وتنتهي بتاريخ: ${data.endDate || "[..../..../....]"}، وتتجدد تلقائيا ما لم يخطر أحد الطرفين الآخر بعدم الرغبة في التجديد قبل 30 يوم من الانتهاء.

المادة الرابعة: التزامات الطرف الأول
• توفير فريق فني وعمال نظافة مؤهلين ومعدات وقطع غيار أصلية.
• الاستجابة للبلاغات الطارئة خلال ${data.responseHours ? `${data.responseHours} - 4 ساعات` : "2 - 4 ساعات"} داخل الرياض، وحسب الاتفاق خارجها.
• تقديم تقرير بعد كل زيارة صيانة أو تنظيف أو عملية توريد.
• الالتزام بمعايير السلامة والجودة والنظافة.
• توريد المنتجات في الموعد المتفق عليه وبالجودة المتفق عليها.
• استخدام مواد تنظيف آمنة ومعتمدة وعدم الإضرار بالممتلكات.

المادة الخامسة: التزامات الطرف الثاني
• تمكين فريق الطرف الأول من دخول الموقع في الأوقات المتفق عليها.
• سداد المستحقات المالية في مواعيدها.
• إبلاغ الطرف الأول بأي عطل أو ملاحظة فور حدوثها.
• عدم تكليف طرف ثالث بأعمال الصيانة أو النظافة المشمولة بالعقد دون إشعار.
• فحص المنتجات الموردة عند الاستلام وإبلاغ الطرف الأول بأي ملاحظة خلال 48 ساعة.

المادة السادسة: المقابل المالي وطريقة الدفع
قيمة العقد: ${data.contractValue || "[................]"} ريال سعودي.
طريقة الدفع: ${paymentLabel(data.paymentMethod)}
طريقة السداد: ${settlementLabel(data.settlementMethod)}
في حال التأخر عن السداد أكثر من 15 يوم يحق للطرف الأول تعليق الخدمة.

المادة السابعة: أحكام التوريد
• يتم فحص المنتجات عند الاستلام، وفي حال وجود تلف أو نقص يتم تعويضها خلال 48 ساعة.
• أسعار التوريد حسب قائمة الأسعار المعتمدة وقت الطلب، وأي تغيير يتم إشعار العميل به قبل التنفيذ.
• يحق للطرف الثاني إلغاء أو تعديل طلب التوريد قبل 48 ساعة من موعد التوصيل.

المادة الثامنة: السرية وحماية البيانات
يلتزم الطرف الأول بالحفاظ على سرية بيانات ومعلومات وممتلكات الطرف الثاني، وعدم استخدامها إلا لتنفيذ العقد، وخاصة للبنوك والجهات الحكومية والمستشفيات.

المادة التاسعة: الضمان
• يضمن الطرف الأول أعمال الصيانة لمدة ${warrantyLabel(data.warrantyDays)} من تاريخ التنفيذ، ويتم إعادة إصلاح أي عطل ناتج عن سوء التنفيذ مجانا خلال فترة الضمان.
• يضمن الطرف الأول أن تكون منتجات النظافة الموردة سليمة ومطابقة للمواصفات، ويتم استبدال أي منتج تالف أو منتهي الصلاحية.
• يضمن الطرف الأول إعادة التنظيف مجانا خلال 24 ساعة في حال وجود ملاحظة معتمدة على جودة التنظيف.

المادة العاشرة: فسخ العقد
يحق لأي طرف فسخ العقد بإشعار كتابي قبل 30 يوم، مع سداد المستحقات حتى تاريخ الفسخ. وفي حال الإخلال الجسيم بأي بند يحق للطرف المتضرر الفسخ فورا بعد إنذار 14 يوم دون معالجة.

المادة الحادية عشرة: القوة القاهرة
لا يتحمل أي طرف المسؤولية عن التأخير الناتج عن ظروف خارجة عن إرادته كالكوارث الطبيعية أو قرارات حكومية.

المادة الثانية عشرة: حل النزاعات
تحل النزاعات وديا، وفي حال تعذر ذلك تكون محكمة الرياض هي الجهة المختصة، ويخضع العقد لأنظمة المملكة العربية السعودية.

المادة الثالثة عشرة: أحكام عامة
يعتبر هذا العقد والملاحق المرفقة به جزءا واحدا لا يتجزأ. أي تعديل لا يكون نافذا إلا بموافقة كتابية من الطرفين.

تم تحرير هذا العقد إلكترونيا من خلال موقع الشركة، ويعتبر توقيع الطرف الثاني بالموافقة الإلكترونية بمثابة توقيع معتمد.

الطرف الأول: شركة راحتك للتشغيل والصيانة
التوقيع: ................... التاريخ: ...................

الطرف الثاني:
الاسم: ${data.clientName || "[يتم تعبئته تلقائيا]"}
التوقيع الإلكتروني: [أوافق على بنود العقد]
التاريخ: ...................
${data.notes ? `\nملاحظات إضافية:\n${data.notes}` : ""}`;
}

function categoryClause(entityType: string): string {
  switch (entityType) {
    case "individual":
      return "صيانة منزلية + تنظيف عام وخاص للمنزل + توريد منتجات نظافة للمنزل.";
    case "company":
      return "عقود صيانة + تنظيف عام للمكاتب والمحلات والمستودعات + توريد شهري لمنتجات النظافة.";
    case "school":
      return "صيانة مرافق تعليمية + تنظيف عام وخاص للفصول والمختبرات ودورات المياه + توريد منتجات نظافة وتعقيم.";
    case "hospital":
      return "صيانة ذات أولوية عالية، استجابة طارئة 24 ساعة + تنظيف وتعقيم طبي متخصص + توريد منتجات تعقيم ونظافة طبية معتمدة.";
    case "bank":
      return "صيانة فروع + تنظيف عام وخاص للفروع بسرية تامة + توريد منتجات نظافة.";
    case "government":
      return "عقود سنوية للصيانة والتنظيف والتوريد حسب الأنظمة واللوائح الحكومية.";
    default:
      return "حسب ما يتم الاتفاق عليه في ملحق خاص.";
  }
}
