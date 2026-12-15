---
type: project
title: Vision and Roadmap
status: active
updated: 2026-12-14
---

# Vision & Roadmap

Pani Aayo! gives every Kathmandu Valley household one trusted place to answer: *when does water come to my tap, is it flowing now, and who do I call?*

| Phase | Scope | Status |
|---|---|---|
| **Phase 0 — Foundation** | Polyrepo scaffold, pani_vault/docs, design system, Dio/sqflite/Riverpod/go_router core, EN/NE l10n, stubbed FCM | 🔄 In progress |
| **Phase 1 — Core 4-Tab MVP** | Saved locations + next-water countdown, bilingual search + OSM nearby map, citizen notices & helplines, 1-tap crowd reports with offline queue, local lead-time reminders | ⏳ Planned |
| **Phase 2 — Intelligence & Engagement** | Reliability Insights tab (`/v1/analytics/*`), home-screen widget (`home_widget`), production FCM wiring, background sync | ⏳ Planned |
| **Phase 3 — Polish & Release** | Accessibility audit, Play/App Store pipeline, crash/performance telemetry | ⏳ Planned |

## Related
- [[01-Product/TODOs]]
- [[04-Features/Features.base]]

## Phase 1 (MVP) — implemented

Core 4-tab offline-first MVP (M01–M07): DB v2 + sync_meta, connectivity/lifecycle auto-sync of queued reports (incl. HTTP 429), live countdown Home hero with 1-tap reports and saved-area management, interactive Explore map with branch filters, cached/filterable Notices + Helplines, multi-preset local reminders. See M01–M07 (status: implemented).


## Phase 2 (Intelligence & Engagement) — implemented

5th tab Insights (`/v1/analytics/branches|area|diff`, offline-cached), FCM push service with stub fallback when Firebase config files are absent plus per-saved-location `/v1/subscriptions` toggles in Settings, periodic `workmanager` background sync (6h), and the Android home-screen widget (`home_widget` + Kotlin `AppWidgetProvider`; iOS WidgetKit documented as follow-up in M10).

## Phase 2.5 / Phase 3 — Retention & Ad-Supported Monetization

Planned habit loops for the Nepal market: window-start check-in deep links, motor/tank fill-up timer during supply windows, offline household jar/tanker expense tracker, live neighbourhood crowd pulse (`GET /v1/reports`), on-device "Water Helper" contribution counter, and non-intrusive AdMob (adaptive/native placements on Insights/Notices/Explore, never blocking countdowns or emergency calls). The widget stays a glanceable launcher into Home. See TODOs.
