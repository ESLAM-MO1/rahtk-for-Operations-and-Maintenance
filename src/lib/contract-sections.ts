import { renderContractText, type ContractData } from "@/lib/contract-template";

export type ContractSection = { title: string; lines: string[] };

/**
 * Splits the rendered contract into titled sections so the UI can present
 * each article of the agreement as its own readable block.
 */
export function buildContractSections(data: ContractData): ContractSection[] {
  const text = renderContractText(data);
  const lines = text.split("\n");

  const sections: ContractSection[] = [];
  let current: ContractSection | null = null;

  const headings = [
    "المادة الأولى: التعريفات",
    "المادة الثانية: نطاق الخدمات",
    "المادة الثالثة: مدة العقد",
    "المادة الرابعة: التزامات الطرف الأول",
    "المادة الخامسة: التزامات الطرف الثاني",
    "المادة السادسة: المقابل المالي وطريقة الدفع",
    "المادة السابعة: أحكام التوريد",
    "المادة الثامنة: السرية وحماية البيانات",
    "المادة التاسعة: الضمان",
    "المادة العاشرة: فسخ العقد",
    "المادة الحادية عشرة: القوة القاهرة",
    "المادة الثانية عشرة: حل النزاعات",
    "المادة الثالثة عشرة: أحكام عامة",
  ];

  for (const line of lines) {
    const trimmed = line.trim();
    if (headings.some((heading) => trimmed.startsWith(heading))) {
      if (current) sections.push(current);
      current = { title: trimmed, lines: [] };
      continue;
    }
    if (current) {
      current.lines.push(trimmed);
    }
  }
  if (current) sections.push(current);

  // Drop empty lines at the edges of each section.
  return sections.map((section) => ({
    title: section.title,
    lines: section.lines.filter((line, index, arr) => {
      if (line.length > 0) return true;
      const prev = arr[index - 1];
      const next = arr[index + 1];
      return Boolean(prev) && Boolean(next);
    }),
  }));
}
