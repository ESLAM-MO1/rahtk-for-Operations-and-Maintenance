# راحتك — منصة التشغيل والصيانة

## البنية

| المجلد | المحتوى |
| --- | --- |
| `front/` | موقع راحتك (Next.js + TypeScript + Tailwind) |
| `back/` | واجهة API (Laravel + PHP) للموبايل |
| `mobile/` | تطبيق راحتك (Flutter) |
| `design/tokens.json` | ألوان وخطوط الهوية مشتركة بين الموقع والتطبيق |
| `tooling/` | مولّد التوكنز وفاحص الكود |
| `ops/` | سكربتات التشغيل |
| `.github/workflows/` | فحص آلي لكل جزء |

## التشغيل

```bash
npm install --prefix front
npm run dev
```

أوامر الجذر `npm run build` و`npm start` تشغّل الموقع من `front/`.

## التطبيق

```bash
cd mobile
flutter pub get
flutter run
```

بنية التطبيق: `core/` للإعدادات والتوكنز والتوجيه، و`features/` لكل شاشة على حدة. الواجهة تستخدم Forui و google_nav_bar و flutter_chat_ui، بألوان الموقع من `design/tokens.json`.

## الواجهة الخلفية

```bash
cd back
composer install
cp .env.example .env
php artisan key:generate
php artisan test
```

## التوكنز

بعد تعديل `design/tokens.json`:

```bash
node tooling/build-tokens.mjs
```

## النشر

يتم النشر بعد التأكد محلياً وبعد موافقة صريحة. لا يتم رفع ملفات `.env` أو مفاتيح التوقيع إلى GitHub.
