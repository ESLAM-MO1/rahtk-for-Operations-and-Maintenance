import { AtSign, Camera, Globe, MessageCircle, Play, Send, Share2, Smartphone, Video } from "lucide-react";
import type { LucideIcon } from "lucide-react";
import type { SocialLink } from "@/modules/content/queries";

const icons: Record<string, LucideIcon> = {
  facebook: Globe,
  twitter: AtSign,
  linkedin: Share2,
  youtube: Video,
  whatsapp: MessageCircle,
  instagram: Camera,
  snapchat: Smartphone,
  telegram: Send,
  googlePlay: Play,
};

// Same round outline style as the Fatoora footer, filled with Rahtk green.
export function SocialIcons({ links }: { links: SocialLink[] }) {
  if (links.length === 0) return null;
  return (
    <ul className="flex flex-wrap items-center gap-2" aria-label="حسابات التواصل الاجتماعي">
      {links.map((link) => {
        const Icon = icons[link.key] ?? MessageCircle;
        return (
          <li key={link.key}>
            <a
              href={link.url}
              target="_blank"
              rel="noopener noreferrer"
              aria-label={link.label}
              title={link.label}
              className="flex size-9 items-center justify-center rounded-full border-2 border-primary text-primary transition-colors hover:bg-primary hover:text-primary-foreground focus-visible:bg-primary focus-visible:text-primary-foreground focus-visible:outline-none"
            >
              <Icon className="size-4" />
            </a>
          </li>
        );
      })}
    </ul>
  );
}
