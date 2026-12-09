# Rahtk — Operations & Maintenance Platform

## Layout

| Path | Contents |
| --- | --- |
| `front/` | Public website (Next.js, TypeScript, Tailwind) |
| `mobile/` | Rahtk Android app (Flutter) |
| `back/` | Laravel API used by the mobile app |
| `design/tokens.json` | Shared brand colors and typography |
| `tooling/` | Design-token generator and CI comment scanner |
| `ops/` | Server provisioning and deployment scripts |
| `.github/workflows/` | CI checks and APK release automation |

## Website

```bash
npm install --prefix front
npm run dev
```

Root scripts `npm run build` and `npm start` run the site from `front/`.

## Mobile app

```bash
cd mobile
flutter pub get
flutter run
```

`core/` holds configuration, tokens, networking, and routing; `features/` holds one folder per screen. Every push under `mobile/**` builds a release APK and publishes it as `apk-<sha7>` in GitHub Releases.

## Backend

```bash
cd back
composer install
cp .env.example .env
php artisan key:generate
php artisan test
```

## Design tokens

After editing `design/tokens.json`, regenerate the Dart and CSS outputs:

```bash
node tooling/build-tokens.mjs
```

## Deployment

Deploy only after local checks pass and with explicit approval. Never commit `.env` files or signing keys.
