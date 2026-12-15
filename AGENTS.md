# Pani Aayo! — Agent Guide

Citizen-facing Flutter app (`org.brainoutofbounds.pani_aayo`) for Kathmandu
Valley water distribution schedules, alerts, and crowd tap reports, backed by
the FastAPI `/v1/*` server in the sibling `nepal_water_distribution` repo
(polyrepo: this app consumes that API, it does not contain it).

## Project Vault (Context Pointers)

Consult `pani_vault/` on demand rather than guessing conventions:

- Before any architecture change: `pani_vault/02-Architecture/App-Architecture.md`, `pani_vault/05-Decisions/`
- Before touching endpoints/models: `pani_vault/02-Architecture/API-Contract.md`
- Before touching screens/routes: `pani_vault/03-Design/Screen-Architecture.md`, `pani_vault/03-Design/Design-System.md`
- Before changing offline storage: `pani_vault/02-Architecture/Offline-Storage.md`
- Before changing alerts: `pani_vault/02-Architecture/Notifications-and-Alerts.md`
- Feature specs: `pani_vault/04-Features/Features.base` (`M01`–`M10`, cross-referencing backend `F01`–`F10`)

## Commands

```bash
flutter pub get
flutter gen-l10n
flutter analyze        # must exit 0
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000   # Android emulator
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000  # iOS simulator / desktop
```

Backend (sibling repo): `.venv/bin/uvicorn server.app:app --reload` in `nepal_water_distribution`.

## Hard Conventions

- **Zero `build_runner`**: hand-written Riverpod (`Notifier`/`AsyncNotifier`/`Provider`), hand-written `fromJson`/`toJson` models, hand-written sqflite. No `*.g.dart`.
- **Feature-first layers**: `lib/features/<feature>/{data,domain,presentation}`. `presentation` never imports `dio` or `sqflite` directly — only repositories/providers.
- **Localization**: every user-facing string lives in both `lib/l10n/app_en.arb` and `lib/l10n/app_ne.arb`. Run `flutter gen-l10n` after editing.
- **Dates**: BS + AD paired display, toggleable in Settings (`calendarPrimary`); optional Devanagari numerals.
- **Offline-first**: repositories read sqflite cache first / on failure; reports queue in `pending_tap_reports` when offline.
- **API base URL**: `--dart-define=API_BASE_URL` with platform debug defaults, overridable at runtime in debug Settings (`api_base_url_override`).
- **Theming**: Material 3 Expressive; water-teal `#0B6E99` fallback seed; `dynamic_color` opt-in; semantic status colors via `ThemeExtension<PaniSemanticColors>`.
- Commit by feature (Conventional Commits), one logical change per commit; simple branch names (`docs`, `foundation`, `features`).