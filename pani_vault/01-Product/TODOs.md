---
type: project
title: TODOs
status: active
updated: 2026-12-14
---

# TODOs

## Phase 0 — Foundation
- [x] Polyrepo scaffold (Android + iOS), `org.brainoutofbounds.pani_aayo`
- [x] Vault, AGENTS.md, README.md
- [x] Core: config, theme/semantic colors, Dio client + models, sqflite bootstrap, preferences, stub notifications, date formatters
- [x] EN/NE ARB + `flutter gen-l10n`
- [x] 4-tab go_router shell + fully functional Settings
- [x] Verify `flutter analyze` + `flutter test` green

## Phase 1 — MVP (P0)
- [x] Saved locations + next-water countdown hero (`M01`)
- [x] Bilingual search + OSM nearby with GPS (`M02`)
- [x] 1-tap crowd reports + offline queue sync (`M03`, `M07`)
- [x] Notices feed + notice detail (`M04`)
- [x] Helplines directory + tap-to-call (`M05`)
- [x] Local lead-time reminders (60m / 15m / evening-before) (`M06`)

## Phase 2 — Intelligence & Engagement
- [x] Insights tab from `/v1/analytics/*` (`M09`)
- [x] Home-screen widget (`M10`, Android; iOS WidgetKit follow-up noted in M10)
- [x] Production FCM push wiring (replace stub) with safe stub fallback when Firebase config is absent
- [x] Periodic background sync (`workmanager`, 6h network-connected)
- [x] Per-saved-location `/v1/subscriptions` management in Settings

## Phase 2.5 / Phase 3 — Retention & Ad-Supported Monetization (AdMob)
Habit-forming open drivers for the Nepal market (no login required; offline-first):
- [ ] **Window-Start Check-In Loop**: notification at supply start ("Water scheduled now — is it flowing?") deep-linking to Home's 1-tap report + live neighbourhood pulse.
- [ ] **Motor / Tank Fill-Up Timer**: in-app countdown during active supply windows so households don't overflow rooftop tanks or dry-run motors.
- [ ] **Household Water & Jar/Tanker Expense Tracker**: offline sqflite log for jar deliveries, private tankers and KUKL fill-ups with monthly spend summary.
- [ ] **Live Neighborhood Crowd Pulse**: recent neighbour tap reports (`GET /v1/reports`) on Home/Explore to check before switching on pumps.
- [ ] **Local "Water Helper" Contribution Counter**: on-device streak/counter for tap reports that helped neighbours.
- [ ] **Non-intrusive Google AdMob integration** (AdMob for native apps; AdSense if a web PWA ships): adaptive banners / native inline cards on Insights, Notices and Explore — never blocking urgent countdowns or emergency helpline calls.
- [ ] **Widget-as-Launcher**: keep the M10 widget glanceable (next window + status); tap opens Home for live crowd pulse & 1-tap check-in rather than replacing app opens.