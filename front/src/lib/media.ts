import { site } from "./env";

export function absoluteImageUrl(url: string): string {
  if (url.startsWith("http")) {
    return url;
  }
  const base = site.url.replace(/\/+$/, "");
  return `${base}/${url.replace(/^\/+/, "")}`;
}
