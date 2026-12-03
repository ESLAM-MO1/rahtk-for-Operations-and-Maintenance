const formatter = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 0,
  maximumFractionDigits: 2,
});

export const SAR = "ر.س";

export function formatSar(halalas: number): string {
  const value = Math.round(halalas) / 100;
  return `${formatter.format(value)} ${SAR}`;
}

export function toHalalas(amount: number): number {
  return Math.round(amount * 100);
}

export function fromHalalas(halalas: number): number {
  return Math.round(halalas) / 100;
}

export function percentOff(price: number, comparePrice: number): number {
  if (comparePrice <= price) return 0;
  return Math.round(((comparePrice - price) / comparePrice) * 100);
}

export function vatOf(net: number, rate: number): number {
  return Math.round((net * rate) / 100);
}
