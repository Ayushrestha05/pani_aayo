---
type: architecture
title: API Contract
status: active
updated: 2026-12-14
---

# API Contract

Source of truth: `nepal_water_distribution/server/app.py` (FastAPI). Base URL resolution in [[02-Architecture/App-Architecture]]: `--dart-define=API_BASE_URL`, debug defaults `http://10.0.2.2:8000` (Android) / `http://127.0.0.1:8000` (iOS), runtime override in debug Settings.

## Endpoints (15 `/v1/*` + health)

| Method & path | Dart model | Notes |
|---|---|---|
| `GET /health` | `HealthStatus` | status, db, schedules, schedule_rows, geocoded/total areas |
| `GET /v1/branches` | `List<BranchInfo>` | branch + latest_schedule + row_count |
| `GET /v1/areas?q&branch&limit&offset` | `List<AreaInfo>` | bilingual search; limit ≤200 |
| `GET /v1/schedules/current?branch&area&horizon_days` | `List<ScheduleRow>` | upcoming BS/AD windows + crowd 6h |
| `GET /v1/nearby?lat&lng&radius_km&limit&include_schedules&horizon_days` | `List<NearbyZone>` | matched_area + optional schedule_row |
| `GET /v1/notices?relevant_only&branch&category&limit&offset` | `List<KuklNotice>` | classified citizen notices |
| `POST /v1/subscriptions` (201) | `AlertSubscription` | rate-limited (15/min/IP); `lead_minutes` 0–1440, default 60 |
| `GET /v1/subscriptions/{id}` | `AlertSubscription` | 404 if unknown |
| `DELETE /v1/subscriptions/{id}` | `{id, active}` | soft-deactivate |
| `POST /v1/reports` (201) | `TapReport` | rate-limited; status `water_flowing`\|`dry_tap` |
| `GET /v1/reports?branch&hours&limit&offset` | `List<TapReport>` | recent crowd reports |
| `GET /v1/analytics/branches` | `List<BranchReliability>` | Phase 2 Insights |
| `GET /v1/analytics/area?q&branch` | `AreaHistory` | Phase 2 |
| `GET /v1/analytics/diff?branch` | `ScheduleDiff` | latest vs previous (Phase 2) |
| `GET /v1/helplines?branch` | `HelplineDirectory` | contacts + tanker/distruption notices |

## Handling

- **429**: server rate-limits POSTs at 15 req/min/IP. Dio interceptor maps 429 to a typed `ApiException.rateLimited`; UI queues reports instead of retrying hot.
- **Pagination**: `limit`/`offset` on areas, notices, reports.
- **Nullables are real**: `lat/lng`, `summary_en/ne`, `category`, window `end_at`, reliability averages may be null — models must tolerate them.