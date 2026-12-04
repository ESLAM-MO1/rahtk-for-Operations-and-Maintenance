-- Track orders pushed from the factory admin to منصة شحن راحتك.
CREATE TABLE IF NOT EXISTS "ShippingDispatch" (
    "id" TEXT NOT NULL,
    "orderId" TEXT NOT NULL,
    "trackingCode" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'sent',
    "response" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ShippingDispatch_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX IF NOT EXISTS "ShippingDispatch_orderId_key" ON "ShippingDispatch"("orderId");
CREATE INDEX IF NOT EXISTS "ShippingDispatch_createdAt_idx" ON "ShippingDispatch"("createdAt");

ALTER TABLE "ShippingDispatch" DROP CONSTRAINT IF EXISTS "ShippingDispatch_orderId_fkey";
ALTER TABLE "ShippingDispatch" ADD CONSTRAINT "ShippingDispatch_orderId_fkey"
    FOREIGN KEY ("orderId") REFERENCES "Order"("id") ON DELETE CASCADE ON UPDATE CASCADE;
