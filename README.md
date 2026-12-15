# Pani Aayo! 💧

Citizen-facing Flutter app for Kathmandu Valley water distribution —
schedules, alerts, and live crowd tap reports — powered by the
`nepal_water_distribution` FastAPI server (`/v1/*`).

- **Package**: `org.brainoutofbounds.pani_aayo` · **Platforms**: Android + iOS
- **Stack**: Flutter · Riverpod (hand-written) · Dio · sqflite + SharedPreferences · go_router (4-tab shell) · flutter_map (OSM) · Material 3 Expressive + `dynamic_color` · EN/NE via `intl` ARB

## Quick start

```bash
# 1. Backend (sibling repo)
cd ../nepal_water_distribution
.venv/bin/uvicorn server.app:app --reload   # http://127.0.0.1:8000/docs

# 2. App
flutter pub get
flutter gen-l10n
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000   # Android emulator
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000  # iOS simulator
```

Without `--dart-define`, debug builds default to `10.0.2.2:8000` on Android
and `127.0.0.1:8000` on iOS/desktop. In debug builds the base URL can also be
overridden in Alerts & Settings → Developer.

## Architecture

Feature-first layered folders (`data → domain → presentation`), offline-first
repositories over Dio + sqflite, hand-written Riverpod providers, and a
`StatefulShellRoute.indexedStack` 4-tab shell: **Home (My Water)** ·
**Explore (Map & Search)** · **Notices & Helplines** · **Alerts & Settings**.

See [`pani_vault/00-Home.md`](pani_vault/00-Home.md) for the knowledge base (roadmap,
API contract, offline schema, design system, features `M01`–`M10`, ADRs) and
[`AGENTS.md`](AGENTS.md) for contributor/agent conventions.

## Development

```bash
flutter analyze   # must pass clean
flutter test
```