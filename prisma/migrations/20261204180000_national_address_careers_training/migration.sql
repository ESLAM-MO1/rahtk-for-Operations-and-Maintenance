-- ═══════════════════════════════════════════════════════════════
-- 1) Saudi National Address — unify every address-bearing table
--    المدينة / الحي / الشارع / رقم المبنى / الرمز البريدي / الرقم الإضافي / العنوان الوطني المختصر
-- ═══════════════════════════════════════════════════════════════

ALTER TABLE "Address" ADD COLUMN IF NOT EXISTS "buildingNumber" TEXT;
ALTER TABLE "Address" ADD COLUMN IF NOT EXISTS "postalCode" TEXT;
ALTER TABLE "Address" ADD COLUMN IF NOT EXISTS "additionalNumber" TEXT;
ALTER TABLE "Address" ADD COLUMN IF NOT EXISTS "shortAddress" TEXT;

ALTER TABLE "Quote" ADD COLUMN IF NOT EXISTS "district" TEXT;
ALTER TABLE "Quote" ADD COLUMN IF NOT EXISTS "street" TEXT;
ALTER TABLE "Quote" ADD COLUMN IF NOT EXISTS "buildingNumber" TEXT;
ALTER TABLE "Quote" ADD COLUMN IF NOT EXISTS "postalCode" TEXT;
ALTER TABLE "Quote" ADD COLUMN IF NOT EXISTS "additionalNumber" TEXT;
ALTER TABLE "Quote" ADD COLUMN IF NOT EXISTS "shortAddress" TEXT;

ALTER TABLE "ServiceRequest" ADD COLUMN IF NOT EXISTS "district" TEXT;
ALTER TABLE "ServiceRequest" ADD COLUMN IF NOT EXISTS "street" TEXT;
ALTER TABLE "ServiceRequest" ADD COLUMN IF NOT EXISTS "buildingNumber" TEXT;
ALTER TABLE "ServiceRequest" ADD COLUMN IF NOT EXISTS "postalCode" TEXT;
ALTER TABLE "ServiceRequest" ADD COLUMN IF NOT EXISTS "additionalNumber" TEXT;
ALTER TABLE "ServiceRequest" ADD COLUMN IF NOT EXISTS "shortAddress" TEXT;

ALTER TABLE "Referral" ADD COLUMN IF NOT EXISTS "street" TEXT;
ALTER TABLE "Referral" ADD COLUMN IF NOT EXISTS "buildingNumber" TEXT;
ALTER TABLE "Referral" ADD COLUMN IF NOT EXISTS "postalCode" TEXT;
ALTER TABLE "Referral" ADD COLUMN IF NOT EXISTS "additionalNumber" TEXT;
ALTER TABLE "Referral" ADD COLUMN IF NOT EXISTS "shortAddress" TEXT;

-- ═══════════════════════════════════════════════════════════════
-- 2) Careers
-- ═══════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS "Job" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "department" TEXT NOT NULL,
    "city" TEXT NOT NULL DEFAULT 'الرياض',
    "employmentType" TEXT NOT NULL DEFAULT 'full_time',
    "description" TEXT NOT NULL,
    "requirements" TEXT NOT NULL,
    "salaryRange" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "position" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Job_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "Job_isActive_position_idx" ON "Job"("isActive", "position");

CREATE TABLE IF NOT EXISTS "CareerApplication" (
    "id" TEXT NOT NULL,
    "number" TEXT NOT NULL,
    "jobId" TEXT NOT NULL,
    "userId" TEXT,
    "fullName" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "phone" TEXT NOT NULL,
    "nationalId" TEXT,
    "city" TEXT NOT NULL,
    "district" TEXT NOT NULL,
    "street" TEXT NOT NULL,
    "buildingNumber" TEXT NOT NULL,
    "postalCode" TEXT NOT NULL,
    "additionalNumber" TEXT,
    "shortAddress" TEXT NOT NULL,
    "experienceYears" TEXT,
    "expectedSalary" TEXT,
    "availableFrom" TEXT,
    "notes" TEXT,
    "cvBytes" BYTEA NOT NULL,
    "cvName" TEXT NOT NULL,
    "cvMime" TEXT NOT NULL,
    "cvSize" INTEGER NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'new',
    "adminNote" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "CareerApplication_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX IF NOT EXISTS "CareerApplication_number_key" ON "CareerApplication"("number");
CREATE INDEX IF NOT EXISTS "CareerApplication_jobId_status_idx" ON "CareerApplication"("jobId", "status");
CREATE INDEX IF NOT EXISTS "CareerApplication_status_createdAt_idx" ON "CareerApplication"("status", "createdAt");

ALTER TABLE "CareerApplication" DROP CONSTRAINT IF EXISTS "CareerApplication_jobId_fkey";
ALTER TABLE "CareerApplication" ADD CONSTRAINT "CareerApplication_jobId_fkey"
    FOREIGN KEY ("jobId") REFERENCES "Job"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- ═══════════════════════════════════════════════════════════════
-- 3) Training
-- ═══════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS "TrainingCourse" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "category" TEXT NOT NULL DEFAULT 'general',
    "description" TEXT NOT NULL,
    "duration" TEXT NOT NULL,
    "mode" TEXT NOT NULL DEFAULT 'onsite',
    "city" TEXT NOT NULL DEFAULT 'الرياض',
    "venue" TEXT,
    "startDate" TIMESTAMP(3),
    "price" INTEGER NOT NULL DEFAULT 0,
    "seats" INTEGER NOT NULL DEFAULT 20,
    "booked" INTEGER NOT NULL DEFAULT 0,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "position" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "TrainingCourse_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "TrainingCourse_isActive_position_idx" ON "TrainingCourse"("isActive", "position");

CREATE TABLE IF NOT EXISTS "TrainingEnrollment" (
    "id" TEXT NOT NULL,
    "number" TEXT NOT NULL,
    "courseId" TEXT NOT NULL,
    "userId" TEXT,
    "fullName" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "phone" TEXT NOT NULL,
    "organization" TEXT,
    "city" TEXT NOT NULL,
    "district" TEXT NOT NULL,
    "street" TEXT NOT NULL,
    "buildingNumber" TEXT NOT NULL,
    "postalCode" TEXT NOT NULL,
    "additionalNumber" TEXT,
    "shortAddress" TEXT NOT NULL,
    "notes" TEXT,
    "status" TEXT NOT NULL DEFAULT 'new',
    "adminNote" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "TrainingEnrollment_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX IF NOT EXISTS "TrainingEnrollment_number_key" ON "TrainingEnrollment"("number");
CREATE INDEX IF NOT EXISTS "TrainingEnrollment_courseId_status_idx" ON "TrainingEnrollment"("courseId", "status");
CREATE INDEX IF NOT EXISTS "TrainingEnrollment_status_createdAt_idx" ON "TrainingEnrollment"("status", "createdAt");

ALTER TABLE "TrainingEnrollment" DROP CONSTRAINT IF EXISTS "TrainingEnrollment_courseId_fkey";
ALTER TABLE "TrainingEnrollment" ADD CONSTRAINT "TrainingEnrollment_courseId_fkey"
    FOREIGN KEY ("courseId") REFERENCES "TrainingCourse"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- ═══════════════════════════════════════════════════════════════
-- 4) Seed content so both pages are real from day one
-- ═══════════════════════════════════════════════════════════════

INSERT INTO "Job" ("id","title","department","city","employmentType","description","requirements","salaryRange","isActive","position","updatedAt") VALUES
('seed-job-ops','أخصائي تشغيل وصيانة','التشغيل والصيانة','الرياض','full_time','متابعة تنفيذ أعمال النظافة والصيانة في مواقع العملاء، الإشراف على الفرق الميدانية، ضبط الجداول الزمنية ورفع تقارير الإنجاز اليومية.','خبرة لا تقل عن سنتين في التشغيل والصيانة، إجادة استخدام الحاسب، رخصة قيادة سارية، إجادة التعامل مع فرق العمل.','4,500 - 6,000 ر.س',true,1,CURRENT_TIMESTAMP),
('seed-job-supervisor','مشرف فرق نظافة','التشغيل والصيانة','الرياض','full_time','قيادة فريق النظافة الميداني، توزيع المهام، متابعة الالتزام بمعايير الجودة والسلامة، وتدريب الأعضاء الجدد.','خبرة 3 سنوات في الإشراف الميداني، مهارات قيادية، معرفة بمواد التنظيف ومعداتها، إجادة اللغة العربية.','5,500 - 7,000 ر.س',true,2,CURRENT_TIMESTAMP),
('seed-job-cs','ممثل خدمة عملاء','خدمة العملاء','الرياض','full_time','استقبال طلبات العملاء ومتابعتها حتى الإغلاق، الرد على الاستفسارات، تنسيق المواعيد مع الفرق الميدانية، وتسجيل الملاحظات في النظام.','خبرة سنة في خدمة العملاء، إجادة الحاسب والرد الكتابي، صبر وحسن تعامل، تفضيل خبرة في قطاع الخدمات.','3,500 - 4,500 ر.س',true,3,CURRENT_TIMESTAMP),
('seed-job-hse','مهندس سلامة وجودة','الجودة والسلامة','الرياض','full_time','بناء وتطبيق إجراءات السلامة والصحة المهنية، إجراء عمليات التفتيش الدوري، إعداد تقارير الحوادث وخطط التحسين.','شهادة هندسة أو سلامة مهنية، خبرة سنتين، معرفة باشتراطات السلامة السعودية، شهادات OSH ميزة.','6,000 - 8,000 ر.س',true,4,CURRENT_TIMESTAMP),
('seed-job-marketing','مسؤول تسويق رقمي','التسويق','عن بُعد','remote','إدارة الحملات الإعلانية والمحتوى الرقمي، متابعة أداء القنوات، وإعداد تقارير النمو الشهرية.','خبرة سنتين في التسويق الرقمي، إجادة أدوات التحليل وإدارة الحملات، مهارات كتابة إعلانية.','4,000 - 6,000 ر.س',true,5,CURRENT_TIMESTAMP)
ON CONFLICT ("id") DO NOTHING;

INSERT INTO "TrainingCourse" ("id","title","category","description","duration","mode","city","venue","startDate","price","seats","isActive","position","updatedAt") VALUES
('seed-course-cleaning','أساسيات النظافة المؤسسية والتعقيم','technical','ورشة عملية تغطي معايير النظافة المؤسسية، اختيار المواد والمعدات، طرق التعقيم الآمن، وجدولة الأعمال في المنشآت.','3 أيام','onsite','الرياض','مقر راحتك - الرياض',TIMESTAMP '2026-12-20 09:00:00',0,20,true,1,CURRENT_TIMESTAMP),
('seed-course-hse','السلامة والصحة المهنية في أعمال التشغيل','safety','التعرف على مخاطر مواد التنظيف والمعدات، استخدام معدات الوقاية، إجراءات الطوارئ، وتوثيق الحوادث وفق الاشتراطات المحلية.','يومان','onsite','الرياض','مقر راحتك - الرياض',TIMESTAMP '2026-12-27 09:00:00',0,25,true,2,CURRENT_TIMESTAMP),
('seed-course-management','إدارة فرق التشغيل والصيانة','management','تخطيط الورديات، توزيع المهام، متابعة مؤشرات الأداء، التعامل مع شكاوى العملاء، وبناء تقارير الإنجاز.','4 ساعات','online','أونلاين','عبر منصة مباشرة',TIMESTAMP '2027-01-10 10:00:00',0,50,true,3,CURRENT_TIMESTAMP),
('seed-course-service','مهارات خدمة العملاء والتواصل المهني','soft-skills','أساليب الاستقبال والرد، إدارة المواقف الصعبة، كتابة المراسلات المهنية، ومتابعة الطلبات حتى الإغلاق.','يوم واحد','onsite','الرياض','مقر راحتك - الرياض',TIMESTAMP '2027-01-17 09:00:00',0,15,true,4,CURRENT_TIMESTAMP)
ON CONFLICT ("id") DO NOTHING;
