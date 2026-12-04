import { db } from "@/lib/db";
import { requireAdmin } from "@/lib/session";

export const dynamic = "force-dynamic";

/** Admin-only: stream an applicant's CV straight from the database. */
export async function GET(_request: Request, { params }: { params: Promise<{ id: string }> }) {
  try {
    await requireAdmin();
  } catch {
    return new Response("Unauthorized", { status: 401 });
  }

  const { id } = await params;
  const application = await db.careerApplication.findUnique({
    where: { id },
    select: { cvBytes: true, cvName: true, cvMime: true },
  });

  if (!application) return new Response("Not found", { status: 404 });

  const safeName = application.cvName.replace(/["\r\n]/g, "");
  const ext = safeName.includes(".") ? safeName.split(".").pop()?.toLowerCase() ?? "pdf" : "pdf";

  return new Response(Buffer.from(application.cvBytes), {
    headers: {
      "Content-Type": application.cvMime || "application/octet-stream",
      "Content-Disposition": `attachment; filename="cv-${id}.${ext}"; filename*=UTF-8''${encodeURIComponent(safeName)}`,
      "Cache-Control": "no-store",
    },
  });
}
