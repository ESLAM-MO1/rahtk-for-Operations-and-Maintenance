import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { adminSettings } from "@/modules/admin/queries";
import { saveSettingAction, saveSocialLinksAction } from "@/modules/admin/actions";
import { getSocialLinks } from "@/modules/content/queries";

export const dynamic = "force-dynamic";

const socialPlatforms = [
  { key: "facebook", label: "فيسبوك" },
  { key: "twitter", label: "تويتر (إكس)" },
  { key: "linkedin", label: "لينكدإن" },
  { key: "youtube", label: "يوتيوب" },
  { key: "whatsapp", label: "واتساب" },
  { key: "instagram", label: "إنستجرام" },
  { key: "snapchat", label: "سنابشات" },
  { key: "telegram", label: "تيليجرام" },
  { key: "googlePlay", label: "جوجل بلاي" },
] as const;

export default async function AdminSettingsPage() {
  const [settings, social] = await Promise.all([adminSettings(), getSocialLinks()]);
  const socialValues = new Map(social.map((link) => [link.key, link.url]));
  const groups = [...new Set(settings.map((setting) => setting.group))];

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold">الإعدادات</h1>
        <p className="text-sm text-muted-foreground">
          قيم عام يستخدمها الموقع. القيم الرقمية تُخزّن كأرقام، والنصوص كنصوص.
        </p>
      </div>

      <section className="space-y-3">
        <h2 className="text-lg font-semibold">أيقونات التواصل الاجتماعي (الفوتر)</h2>
        <p className="text-sm text-muted-foreground">
          الصق رابط الحساب كاملاً (يبدأ بـ https://). اترك الحقل فارغاً لإخفاء الأيقونة.
        </p>
        <form action={saveSocialLinksAction} className="grid gap-3 rounded-xl border bg-card p-4 sm:grid-cols-2">
          {socialPlatforms.map((platform) => (
            <div key={platform.key} className="space-y-1.5">
              <input type="hidden" name="socialKey" value={platform.key} />
              <label className="text-xs text-muted-foreground" htmlFor={`social-${platform.key}`}>
                {platform.label}
              </label>
              <Input
                id={`social-${platform.key}`}
                name="socialUrl"
                defaultValue={socialValues.get(platform.key) ?? ""}
                placeholder="https://"
              />
            </div>
          ))}
          <div className="sm:col-span-2">
            <Button type="submit" variant="outline">حفظ أيقونات التواصل</Button>
          </div>
        </form>
      </section>

      {groups.map((group) => (
        <section key={group} className="space-y-3">
          <h2 className="text-lg font-semibold">{group}</h2>
          <div className="grid gap-3">
            {settings
              .filter((setting) => setting.group === group)
              .map((setting) => (
                <form key={setting.key} action={saveSettingAction} className="grid items-end gap-3 rounded-xl border bg-card p-4 sm:grid-cols-[minmax(0,1fr)_minmax(0,1.2fr)_auto]">
                  <input type="hidden" name="key" value={setting.key} />
                  <input type="hidden" name="group" value={setting.group} />
                  <div className="space-y-1.5">
                    <p className="text-xs text-muted-foreground">المفتاح</p>
                    <p className="font-mono text-sm" dir="ltr">{setting.key}</p>
                  </div>
                  <div className="space-y-1.5">
                    <label className="text-xs text-muted-foreground" htmlFor={`v-${setting.key}`}>القيمة</label>
                    <Input id={`v-${setting.key}`} name="value" defaultValue={String(setting.value)} dir="ltr" className="font-mono" />
                  </div>
                  <Button type="submit" variant="outline">حفظ</Button>
                </form>
              ))}
          </div>
        </section>
      ))}

      <form action={saveSettingAction} className="space-y-3 rounded-xl border border-dashed bg-muted/20 p-4">
        <p className="text-sm font-medium">إضافة إعداد جديد</p>
        <div className="grid gap-3 sm:grid-cols-3">
          <div className="space-y-1.5">
            <label className="text-xs text-muted-foreground" htmlFor="new-key">المفتاح</label>
            <Input id="new-key" name="key" placeholder="contact.phone" required dir="ltr" className="font-mono" />
          </div>
          <div className="space-y-1.5">
            <label className="text-xs text-muted-foreground" htmlFor="new-value">القيمة</label>
            <Input id="new-value" name="value" required dir="ltr" className="font-mono" />
          </div>
          <div className="space-y-1.5">
            <label className="text-xs text-muted-foreground" htmlFor="new-group">المجموعة</label>
            <Input id="new-group" name="group" defaultValue="general" />
          </div>
        </div>
        <Button type="submit" variant="outline" size="sm">إضافة إعداد</Button>
      </form>
    </div>
  );
}
