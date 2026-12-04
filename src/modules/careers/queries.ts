import "server-only";
import { db } from "@/lib/db";

/** Public: only active jobs, in the admin-defined order. */
export async function publicJobs() {
  return db.job.findMany({
    where: { isActive: true },
    orderBy: [{ position: "asc" }, { createdAt: "desc" }],
    select: {
      id: true,
      title: true,
      department: true,
      city: true,
      employmentType: true,
      description: true,
      requirements: true,
      salaryRange: true,
    },
  });
}

/** Admin: every job plus its application counts. */
export async function adminJobs() {
  return db.job.findMany({
    orderBy: [{ position: "asc" }, { createdAt: "desc" }],
    include: { _count: { select: { applications: true } } },
  });
}

export type CareerApplicationFilter = { status?: string; jobId?: string };

/** Admin: newest applications first, with the job title attached. */
export async function adminCareerApplications(filters?: CareerApplicationFilter) {
  return db.careerApplication.findMany({
    where: {
      ...(filters?.status ? { status: filters.status } : {}),
      ...(filters?.jobId ? { jobId: filters.jobId } : {}),
    },
    orderBy: { createdAt: "desc" },
    take: 300,
    include: { job: { select: { title: true, department: true } } },
  });
}

/** Admin dashboard counters. */
export async function careersSummary() {
  const [total, byStatus] = await Promise.all([
    db.careerApplication.count(),
    db.careerApplication.groupBy({ by: ["status"], _count: { _all: true } }),
  ]);
  return {
    total,
    byStatus: Object.fromEntries(byStatus.map((row) => [row.status, row._count._all])),
  };
}
