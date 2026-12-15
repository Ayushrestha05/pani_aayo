---
type: architecture
title: Offline Storage
status: active
updated: 2026-12-14
---

# Offline Storage

## sqflite (`pani_aayo.db`, version 2 (v1->v2 onUpgrade adds `cached_json` + `alert_subscriptions`, preserving v1 tables))

| Table | Purpose | Key columns |
|---|---|---|
| `saved_locations` | User-pinned areas (My Water) | `id`, `branch`, `area_name`, `name_ne`, `lat`, `lng`, `created_at` |
| `cached_schedule_rows` | Last fetched `/v1/schedules/current` rows per area/branch | `row_id` PK, `branch`, `area_query`, `payload_json`, `fetched_at` |
| `cached_notices` | Last fetched `/v1/notices` | `id` PK, `payload_json`, `fetched_at` |
| `pending_tap_reports` | Offline/429 report queue | `id`, `branch`, `area`, `zone`, `status`, `note`, `queued_at` |
| `sync_meta` | Per-resource last-sync stamps (`schedules_last_sync`, `notices_last_sync`, `helplines:<branch>`) | `key` PK, `value`, `updated_at` |
| `cached_json` | Generic JSON cache (branches, helplines, analytics) | `cache_key` PK, `payload_json`, `fetched_at` |
| `alert_subscriptions` | Phase 2 server subscriptions per saved location | `id` (server id), `saved_location_id`, `branch`, `area_query`, `lead_minutes`, `active` |

## SharedPreferences keys

`locale` (`en`|`ne`) · `theme_mode` (`system`|`light`|`dark`) · `use_dynamic_color` (bool) · `calendar_primary` (`bs`|`ad`) · `devanagari_digits` (bool) · `api_base_url_override` (String?, debug) · lead-time prefs under `alert_lead_minutes` + `reminders_enabled` (bool) + `reminder_presets` (string list: `fifteenMin`/`oneHour`/`eveningBefore`) · `onboarding_completed` (bool, first-run gate to `/home`) · `last_seen_changelog_version` (String?, last app version whose release notes were seen; seeded silently on onboarding completion / first launch after upgrade detection, then updated when the What's New modal is dismissed).

Managed by `PreferencesService` + `AppSettingsController` (Riverpod `Notifier`). See [[05-Decisions/ADR-002-Handwritten-Riverpod-Dio-Sqflite]].

AppDatabase typed helpers: `getSyncStamp`/`setSyncStamp`, `readJsonCache`/`writeJsonCache`; `@visibleForTesting` `fromDatabase`/`openInMemory` (sqflite_common_ffi in tests).
