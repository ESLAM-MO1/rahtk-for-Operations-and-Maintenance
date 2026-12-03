/** Money in this project is stored in halalas (100 halalas = 1 SAR). */
export const HALALAS_PER_POINT = 100; // Redemption: 1 point = 1 SAR.
export const HALALAS_PER_EARNED_POINT = 1000; // Earning: 1 point per 10 SAR delivered.

export function pointsToHalalas(points: number): number {
  return Math.max(0, Math.floor(points)) * HALALAS_PER_POINT;
}
