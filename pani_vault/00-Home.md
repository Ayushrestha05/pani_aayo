---
type: moc
title: Pani Aayo!
status: active
updated: 2026-12-14
---

# Pani Aayo! — Project Vault

Knowledge base for **Pani Aayo!** (`org.brainoutofbounds.pani_aayo`), the citizen-facing Flutter app for Kathmandu Valley water distribution. Backend: sibling polyrepo `nepal_water_distribution` (FastAPI `/v1/*`).

## Navigation

### Product
- [[01-Product/Vision-and-Roadmap]] — Phases 0–3
- [[01-Product/TODOs]] — Prioritized sprint checklist

### Architecture
- [[02-Architecture/App-Architecture]] — Feature-first layers, Riverpod, errors
- [[02-Architecture/API-Contract]] — All backend endpoints mapped to Dart models
- [[02-Architecture/Offline-Storage]] — sqflite schema + SharedPreferences keys
- [[02-Architecture/Notifications-and-Alerts]] — Stub FCM + local reminders; future push contract

### Design
- [[03-Design/Screen-Architecture]] — Routes, 4 tabs, screen states
- [[03-Design/Design-System]] — Material 3 Expressive tokens, semantic colors, typography

### Features & Decisions
- [[04-Features/Features.base]] — Obsidian Base of mobile features `M01`–`M10`
- [[05-Decisions/ADR-001-Polyrepo-Separation]]
- [[05-Decisions/ADR-002-Handwritten-Riverpod-Dio-Sqflite]]
- [[05-Decisions/ADR-003-Flutter-Map-OSM]]
- [[05-Decisions/ADR-004-Material-Expressive-Dynamic-Color]]
- [[05-Decisions/ADR-005-Stubbed-FCM-Plus-Local-Notifications]]