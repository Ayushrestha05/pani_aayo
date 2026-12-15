---
type: design
title: Screen Architecture
status: active
updated: 2026-12-14
---

# Screen Architecture

`go_router` `StatefulShellRoute.indexedStack` — 5 tabs (Phase 2), each with its own navigation stack, Material 3 `NavigationBar`.

| Tab | Route | Screen | Primary actions |
|---|---|---|---|
| 0 Home | `/home` | My Water | saved areas, next-water countdown, 1-tap crowd report |
| 1 Explore | `/explore` | Map & Search | bilingual area search, OSM map, GPS nearby |
| 2 Insights | `/insights` | Reliability Insights | branches (dry vs monsoon bars), my-area history + crowd ratio, schedule diffs |
| 3 Notices | `/notices` | Notices & Helplines | segmented: citizen notices / contacts & tankers |
| 4 Settings | `/settings` | Alerts & Settings | subscriptions, push alerts per saved location, EN/NE, BS/AD, theme/dynamic color, API URL (debug) |

Detail routes: `/home/schedule/:rowId`, `/explore/area`, `/notices/:id`, `/settings/changelog` (full What's New release history). Tab order: Home · Explore · Insights · Notices · Settings.

First-run route: `/onboarding` (top-level `GoRoute` outside the shell, so no bottom `NavigationBar`) — 2-step welcome + location setup (GPS / map tap / text search → `/v1/nearby` or `/v1/areas`, saving selections to `saved_locations`). Router `redirect` rule: while `onboarding_completed` is false every route redirects to `/onboarding`; once true, `/onboarding` redirects to `/home`.

## States (every data screen)

Loading skeleton → content | empty (localized CTA, e.g. Home → Explore) | offline (cached data + banner) | error (localized message + retry). See Templates/Screen.
Update changelog: when an existing user opens a newer app version, AppShell shows all unseen releases (since `last_seen_changelog_version`) once — bottom sheet on mobile, centered dialog at >=600px — in EN/NE with BS+AD dates, then persists the current version. Fresh installs seed `last_seen_changelog_version` during onboarding, so the modal never double-shows.
