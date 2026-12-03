// Package artwork — self-hosted WebP files so they paint immediately.
const packageArt: Record<string, string> = {
  home: "/brand/pkg-home.webp",
  mosque: "/brand/pkg-mosque.webp",
  school: "/brand/pkg-school.webp",
  hotel: "/brand/pkg-hotel.webp",
  restaurant: "/brand/pkg-hotel.webp",
  car: "/brand/pkg-car.webp",
};

export function isPhoto(src: string | null | undefined): boolean {
  return Boolean(src);
}

export function getPackageArt(audience: string, image?: string | null): string | null {
  return image ?? packageArt[audience] ?? null;
}
