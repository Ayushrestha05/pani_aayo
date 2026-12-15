---
type: architecture
title: Notifications and Alerts
status: active
updated: 2026-12-14
---

# Notifications & Alerts

- `PushNotificationService` (abstract): `initialize`/`getToken`/`subscribe`/`unsubscribe`. `StubPushNotificationService` remains the safe fallback (ADR-005); production wiring is `FcmPushNotificationService` selecting via `firebaseAvailableProvider`.
- Firebase bootstrap (main.dart): `Firebase.initializeApp()` is attempted at startup; if `google-services.json` / `GoogleService-Info.plist` are absent it throws and the app stays in stub/local-only mode (`pushNotificationServiceProvider` -> stub, Settings shows the "Firebase not configured" banner) while local reminders keep working offline. When configured, foreground FCM messages are displayed via `LocalReminderService.show`, token refresh is logged, and `subscribe` POSTs `{channel: fcm, target: token, branch, area_query, lead_minutes, notify_notices: true}` to `/v1/subscriptions`.
- `LocalReminderService` wraps `flutter_local_notifications`: multi-preset lead-time reminders (`fifteenMin`, `oneHour`, `eveningBefore` = previous day 20:00 Asia/Kathmandu) planned purely by `ReminderPlanner` (deterministic ids, past skipped, capped at 48), rescheduled by `ReminderCoordinator` on schedule/settings changes and on boot via the scheduled-notification receivers. `requestPermission()` handles Android 13+ / iOS.
- Server contract (Phase 2 push): `POST /v1/subscriptions` with `{channel: "fcm", target: <token>, branch, area_query, lead_minutes (default 60), notify_notices}`; `DELETE /v1/subscriptions/{id}` to deactivate. Rate-limited 15/min/IP.
- Per-saved-location push toggles live in Settings (`SubscriptionsRepository`): subscribe/unsubscribe via the push service (DELETE `/v1/subscriptions/{id}` for server ids > 0) and persist rows in `alert_subscriptions` in both modes; HTTP 429 surfaces localized feedback.
- Background sync: `workmanager` periodic task (6h, network-connected) re-runs schedules refresh + pending-report flush + reminder reschedule + widget update in a headless isolate (`callbackDispatcher`).