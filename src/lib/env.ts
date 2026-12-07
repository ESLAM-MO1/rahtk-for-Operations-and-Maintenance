import "server-only";
import { z } from "zod";

const schema = z.object({
  DATABASE_URL: z.string().min(1, "DATABASE_URL is required"),
  AUTH_SECRET: z.string().min(16, "AUTH_SECRET must be at least 16 chars"),
  APP_URL: z.string().url().default("http://localhost:3000"),
  VAT_RATE: z.coerce.number().min(0).max(100).default(15),
  SHIPPING_FLAT: z.coerce.number().int().min(0).default(2500),
  FREE_SHIPPING_THRESHOLD: z.coerce.number().int().min(0).default(30000),
  WHATSAPP_NUMBER: z.string().default("966500000000"),
  CRON_SECRET: z.string().min(8).default("local-cron-secret"),
  PAYMENT_MOYASAR_SECRET_KEY: z.string().optional(),
  GOOGLE_CLIENT_ID: z.string().optional(),
  GOOGLE_CLIENT_SECRET: z.string().optional(),
  SMTP_HOST: z.string().optional(),
  SMTP_PORT: z.string().optional(),
  SMTP_SECURE: z.string().optional(),
  SMTP_USER: z.string().optional(),
  SMTP_PASS: z.string().optional(),
  SMTP_FROM: z.string().optional(),
  SMTP_FROM_NAME: z.string().optional(),
  SHIPPING_API_URL: z.string().url().optional(),
  SHIPPING_PARTNER_SECRET: z.string().optional(),
  SMS_API_URL: z.string().url().optional(),
  SMS_API_KEY: z.string().optional(),
  SMS_SENDER: z.string().optional(),
});

const parsed = schema.safeParse(process.env);

if (!parsed.success) {
  const issues = parsed.error.issues.map((i) => `${i.path.join(".")}: ${i.message}`).join("\n");
  throw new Error(`Invalid environment:\n${issues}`);
}

export const env = parsed.data;

export const site = {
  name: "راحتك",
  nameEn: "RAHTK",
  tagline: "نظافة تريحك.. وصيانة تريح بالك",
  url: env.APP_URL,
  whatsapp: env.WHATSAPP_NUMBER,
} as const;

export const commerce = {
  currency: "SAR",
  vatRate: env.VAT_RATE,
  shippingFlat: env.SHIPPING_FLAT,
  freeShippingThreshold: env.FREE_SHIPPING_THRESHOLD,
} as const;
