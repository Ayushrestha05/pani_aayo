---
type: adr
id: ADR-005-
title: Stubbed FCM + Local Notifications
status: accepted
date: 2026-12-14
---

# ADR-005-: Stubbed FCM + Local Notifications

## Context
See pani_vault/02-Architecture and pani_vault/01-Product/Vision-and-Roadmap.

## Decision
Phase 0 ships a PushNotificationService interface with a stub FCM adapter (no Firebase) plus flutter_local_notifications for lead-time reminders. Production FCM (POST /v1/subscriptions) plugs in behind the same interface in Phase 2.

## Consequences
Keeps Phase 0 shippable without Firebase/store accounts; seams (API contract, service interfaces) allow swapping implementations without UI changes.
