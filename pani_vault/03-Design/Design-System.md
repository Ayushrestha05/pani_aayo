---
type: design
title: Design System
status: active
updated: 2026-12-14
---

# Design System — Material 3 Expressive

- **Seed fallback**: water-teal `#0B6E99` → light/dark `ColorScheme.fromSeed`; opt-in `dynamic_color` (`DynamicColorBuilder`) replaces it from system Material You when enabled in Settings.
- **Semantic status tokens**: `ThemeExtension<PaniSemanticColors>` — `waterFlowing`, `dryTap`, `disruptionWarning`, `verifiedBadge` — harmonized with the active (possibly dynamic) scheme via `harmonizeWith()`.
- **Typography**: Plus Jakarta Sans (Latin/UI) + Noto Sans Devanagari (Nepali) via `google_fonts`.
- **Shapes/motion**: Material 3 Expressive emphasis — larger corner radii on hero cards, expressive motion defaults.
- **Dates**: BS+AD paired chips (e.g. `२४ मंसिर २०८२ · 9 Dec 2025`); primary calendar toggleable; Devanagari numerals optional.
- **Modes**: Light / Dark / System, persisted in SharedPreferences.