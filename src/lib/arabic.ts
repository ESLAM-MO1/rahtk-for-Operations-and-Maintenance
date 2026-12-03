// Arabic counts need different wording for one, two and the rest, so callers pass all three.
export function arabicCount(value: number, one: string, two: string, many: string) {
  if (value === 1) return one;
  if (value === 2) return two;
  return `${value} ${many}`;
}
