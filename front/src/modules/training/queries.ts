import "server-only";
import { db } from "@/lib/db";

/** Public: active courses with their real remaining seats. */
export async function publicCourses() {
  const courses = await db.trainingCourse.findMany({
    where: { isActive: true },
    orderBy: [{ position: "asc" }, { startDate: "asc" }],
  });

  const counts = await db.trainingEnrollment.groupBy({
    by: ["courseId"],
    where: { status: { not: "cancelled" } },
    _count: { _all: true },
  });
  const taken = new Map(counts.map((row) => [row.courseId, row._count._all]));

  return courses.map((course) => {
    const booked = taken.get(course.id) ?? 0;
    return {
      ...course,
      booked,
      seatsLeft: Math.max(0, course.seats - booked),
    };
  });
}

export async function adminCourses() {
  const courses = await db.trainingCourse.findMany({
    orderBy: [{ position: "asc" }, { startDate: "asc" }],
    include: { _count: { select: { enrollments: true } } },
  });
  const counts = await db.trainingEnrollment.groupBy({
    by: ["courseId"],
    where: { status: { not: "cancelled" } },
    _count: { _all: true },
  });
  const taken = new Map(counts.map((row) => [row.courseId, row._count._all]));
  return courses.map((course) => ({
    ...course,
    activeCount: taken.get(course.id) ?? 0,
  }));
}

export async function adminTrainingEnrollments(filters?: { status?: string; courseId?: string }) {
  return db.trainingEnrollment.findMany({
    where: {
      ...(filters?.status ? { status: filters.status } : {}),
      ...(filters?.courseId ? { courseId: filters.courseId } : {}),
    },
    orderBy: { createdAt: "desc" },
    take: 300,
    include: { course: { select: { title: true } } },
  });
}

export async function trainingSummary() {
  const [total, byStatus, courseCount] = await Promise.all([
    db.trainingEnrollment.count(),
    db.trainingEnrollment.groupBy({ by: ["status"], _count: { _all: true } }),
    db.trainingCourse.count({ where: { isActive: true } }),
  ]);
  return {
    total,
    courseCount,
    byStatus: Object.fromEntries(byStatus.map((row) => [row.status, row._count._all])),
  };
}
