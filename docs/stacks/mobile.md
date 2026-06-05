# Stack Preset: Mobile

**For:** React Native + Expo apps. iOS + Android from one codebase.

---

## Stack

### App
- **Framework:** Expo SDK 52+ (managed workflow default)
- **Language:** TypeScript strict
- **Navigation:** Expo Router (file-based, type-safe)
- **Styling:** NativeWind (Tailwind for RN) OR Tamagui
- **UI library:** React Native Paper OR Tamagui (matches styling choice)
- **State (server):** TanStack Query
- **State (client):** Zustand
- **Forms:** React Hook Form + Zod
- **Icons:** lucide-react-native

### Backend
- Same as `web-saas.md` (NestJS or Hono + Prisma + Postgres)
- Auth tokens via secure store (`expo-secure-store`)

### Mobile-specific infra
- **Push notifications:** Expo Notifications + EAS
- **Updates:** Expo Updates (OTA)
- **Storage:** `expo-secure-store` (secrets) + AsyncStorage (preferences) + SQLite/MMKV (cache)
- **File uploads:** Direct-to-S3 via signed URLs
- **Build & ship:** EAS Build + EAS Submit

### Monitoring
- **Errors:** Sentry (React Native SDK)
- **Analytics:** PostHog or Mixpanel (mobile-friendly)
- **Crashes:** Sentry covers it; can add Bugsnag if needed

### Dev tooling
- **Package manager:** pnpm (or npm if Expo has issues)
- **Testing:** Jest + React Native Testing Library
- **E2E:** Maestro (modern, simpler) or Detox

---

## When to Pick This Preset

- Mobile-first product (Android + iOS)
- App that needs offline-first
- App that needs camera, push, location, background work
- App where web is secondary or non-existent

## When NOT to Pick This Preset

- Web-first product → use `web-saas.md`
- Need native performance for heavy compute → consider native (Swift/Kotlin)
- App is mostly a thin webview → just build the web version

---

## Hidden Cost Sanity Check

| Item | Cost |
|---|---|
| Apple Developer Program | $99/yr |
| Google Play Console | $25 one-time |
| EAS Build (free tier 30/mo) | $0-19/mo |
| Backend (same as web preset) | $30-100/mo |
| Push notifications via Expo | Free |

---

## NFR Defaults

- App size: <50MB binary
- Cold start: <3s
- Frame rate: 60fps on flows users see often
- Offline: critical reads work; writes queue and retry
- Accessibility: iOS VoiceOver + Android TalkBack tested

---

## Folder Structure Default

```
<project>/
├── app/                     # Expo Router file-based routes
│   ├── (auth)/
│   ├── (tabs)/
│   ├── _layout.tsx
│   └── +not-found.tsx
├── src/
│   ├── components/          # reusable UI
│   ├── features/            # feature modules
│   ├── hooks/
│   ├── services/            # API clients
│   ├── store/               # zustand
│   ├── lib/                 # utils
│   ├── types/
│   └── constants/
├── assets/                  # images, fonts
├── docs/                    # Shipkit docs
├── memory/
├── prompts/
├── checklists/
├── CLAUDE.md
├── app.config.ts            # Expo config (use .ts not .json)
├── eas.json
└── package.json
```

---

## Distribution & Release

- **Dev builds:** Expo Dev Client (install once, OTA updates after)
- **Internal testing:** EAS Internal Distribution + TestFlight (iOS) + Internal Track (Android)
- **Production:** App Store + Google Play via EAS Submit
- **OTA updates:** Expo Updates for non-native changes

## Mobile-Specific Gotchas (lessons learned)

- iOS Simulator ≠ real device — test on real hardware before claiming "done"
- Apple review takes 1-7 days — plan releases accordingly
- Push notification setup is its own mini-project — budget time
- Permissions UX (location, notifications, camera) needs explicit handling
- App Store screenshots + metadata take half a day to prepare well
