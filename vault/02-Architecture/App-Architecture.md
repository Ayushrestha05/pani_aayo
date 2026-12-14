---
type: architecture
title: App Architecture
status: active
updated: 2026-12-14
---

# App Architecture

Feature-first layered architecture. Dependencies point inward only.

## Layers

```mermaid
flowchart LR
    subgraph App [Pani Aayo! Flutter App]
        UI[presentation<br/>screens + widgets]
        RP[Riverpod providers<br/>Notifier / AsyncNotifier]
        REPO[data repositories<br/>offline-first]
        DIO[Dio ApiClient<br/>/v1/*]
        DB[(sqflite cache)]
        PREFS[(SharedPreferences)]
        NOTIF[NotificationService]
    end
    API[nepal_water_distribution FastAPI /v1/*]
    UI <--> RP
    RP <--> REPO
    REPO <--> DIO
    REPO <--> DB
    RP <--> PREFS
    RP <--> NOTIF
    DIO <--> API
```

- `lib/core/` — config, theme, network (`ApiClient`, `ApiException`, models), storage (`AppDatabase`, `PreferencesService`), notifications, date utils, router.
- `lib/features/<feature>/data|domain|presentation/` — each feature owns its repository (data), entities/use-cases (domain), screens/widgets (presentation). Presentation never imports `dio`/`sqflite`.
- Hand-written Riverpod only (zero `build_runner`, see [[05-Decisions/ADR-002-Handwritten-Riverpod-Dio-Sqflite]]): simple values via `Provider`, settings via `Notifier<AppSettings>`, async screens via `AsyncNotifierProvider` / `FutureProvider`.

## Errors

Repositories surface `AppException` (typed, from `ApiException`/cache failures). UI maps them to localized empty/offline/error states — never raw Dio errors.

## Rules

- All user-facing strings in `app_en.arb` + `app_ne.arb`; run `flutter gen-l10n`.
- BS+AD paired dates; Devanagari numerals toggleable.
- Offline-first: serve sqflite cache on network failure; queue tap reports.