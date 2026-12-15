---
type: architecture
title: Notifications and Alerts
status: active
updated: 2026-12-14
---

# Notifications & Alerts

- `PushNotificationService` (abstract): token registration, topic/branch subscription. Phase 0 ships `StubPushNotificationService` — logs actions, no Firebase dependency (ADR-005).
- `LocalReminderService` wraps `flutter_local_notifications`: multi-preset lead-time reminders (`fifteenMin`, `oneHour`, `eveningBefore` = previous day 20:00 Asia/Kathmandu) planned purely by `ReminderPlanner` (deterministic ids, past skipped, capped at 48), rescheduled by `ReminderCoordinator` on schedule/settings changes and on boot via the scheduled-notification receivers. `requestPermission()` handles Android 13+ / iOS.
- Server contract (Phase 2 push): `POST /v1/subscriptions` with `{channel: "fcm", target: <token>, branch, area_query, lead_minutes (default 60), notify_notices}`; `DELETE /v1/subscriptions/{id}` to deactivate. Rate-limited 15/min/IP.
- Production FCM wiring replaces the stub behind the same interface; UI/providers must not change.