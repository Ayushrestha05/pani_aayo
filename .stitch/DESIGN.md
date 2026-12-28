---
name: "Pani Aayo! — Civic Water Design System"
description: "Hybrid Material Civic + Transit Dock design system for Pani Aayo!, a bilingual (EN / नेपाली) Kathmandu Valley (KUKL) water schedule and crowd-reporting mobile app."
---

## Overview

**Pani Aayo!** is a civic utility mobile app for Kathmandu Valley citizens tracking KUKL water distribution schedules, live crowd tap reports, disruption notices, reliability insights, and tanker helplines.

### Brand & Iconography
- **Primary Brand Mark**: Official water droplet SVG (`assets/app_icon.svg` / `node_10915243004837513607`) featuring a white droplet with an internal wave cut and base ripple over a vertical water-teal gradient (`#1288B8 -> #0B6E99 -> #07587F`).
- **Usage Rules**:
  - **Onboarding Hero**: Centered at `72×72px` (`rounded-2xl`) above the welcome headline.
  - **Top App Bar**: Compact `32×32px` or `36×36px` (`rounded-lg`) brand mark beside the `Pani Aayo!` title on primary root screens.
  - **About & Changelog**: `48×48px` (`rounded-xl`) header badge in Settings / What's New.
- **UI Iconography**: Google Material Symbols Outlined (`20px–24px`), uniform stroke weight, filled (`FILL 1`) only for active navigation tabs and primary status indicators.

### Design Philosophy & Anti-Slop Rules
The visual language pairs **Direction A (Clean Material Civic)** surfaces, cards, and typography with **Direction B's streamlined 4-tab bottom dock and top-bar Settings gear**:
1. **Strict 60 / 30 / 10 Color Discipline**:
   - **60%** calm, solid neutral canvas (deep neutral charcoal in Dark mode; crisp daylight off-white in Light mode).
   - **30%** understated elevated surfaces, 1px hairline dividers, and a 3-step text opacity hierarchy (100% headings, 80% body, 60% metadata).
   - **10%** brand water-teal (`#0B6E99` / `#389FD0`) reserved strictly for primary CTAs, active navigation state, supply-window bars, and the `Water flowing` action.
2. **Zero AI-Slop**:
   - No flashy gradients on cards or backgrounds (gradient exists only inside the official `app_icon.svg` mark).
   - No neon glows, no decorative glassmorphism (`backdrop-blur`), no `border-l-4` accent stripes, no stacked tinted pill badges, and no nested boxed sub-cards inside cards.
   - Let whitespace and quiet 1px hairline dividers separate content.

---

## Colors

All foreground/background pairs meet **WCAG AA (>= 4.5:1)** contrast. Dark mode is the default capture polarity; Light mode is tuned for high-glare outdoor Kathmandu daylight readability.

- **Semantic Status Rules**:
  - `water-flowing`: Brand water-teal, used exclusively for active water supply and the 1-tap `Water flowing` action.
  - `dry-tap`: Reserved strictly for `Dry tap` alerts/actions and critical supply outages.
  - `disruption-warning`: Warm amber reserved for KUKL disruption notices and schedule changes.
  - `verified-badge`: Calm emerald reserved for verified branch/official data indicators.
  - **Never rely on color alone**: Always pair semantic color with a Material Symbol icon and explicit text label.

```yaml
colors:
  brand-teal-top: "#1288B8"
  brand-teal: "#0B6E99"
  brand-teal-deep: "#07587F"
  dark:
    surface: "#111214"
    on-surface: "#F4F4F5"
    surface-container: "#181A1D"
    surface-container-high: "#202327"
    on-surface-body: "#D4D4D8"
    on-surface-variant: "#9CA3AF"
    outline: "#2E3238"
    outline-variant: "#23262B"
    primary: "#0B6E99"
    on-primary: "#FFFFFF"
    primary-light: "#389FD0"
    primary-muted: "#122B38"
    on-primary-muted: "#BAE6FD"
    water-flowing: "#0B6E99"
    on-water-flowing: "#FFFFFF"
    dry-tap: "#2B1416"
    on-dry-tap: "#FCA5A5"
    dry-tap-border: "#7F292E"
    disruption-warning: "#2E2208"
    on-disruption-warning: "#FCD34D"
    verified-badge: "#0D3324"
    on-verified-badge: "#86EFAC"
  light:
    surface: "#F8FAFC"
    on-surface: "#0F172A"
    surface-container: "#FFFFFF"
    surface-container-high: "#F1F5F9"
    on-surface-body: "#334155"
    on-surface-variant: "#64748B"
    outline: "#CBD5E1"
    outline-variant: "#E2E8F0"
    primary: "#0B6E99"
    on-primary: "#FFFFFF"
    primary-light: "#0B6E99"
    primary-muted: "#E0F2FE"
    on-primary-muted: "#07587F"
    water-flowing: "#0B6E99"
    on-water-flowing: "#FFFFFF"
    dry-tap: "#FEE2E2"
    on-dry-tap: "#991B1B"
    dry-tap-border: "#FCA5A5"
    disruption-warning: "#FEF3C7"
    on-disruption-warning: "#92400E"
    verified-badge: "#DCFCE7"
    on-verified-badge: "#166534"
```

---

## Typography

A single clean UI family (**Plus Jakarta Sans**) paired with **Noto Sans Devanagari** for Nepali script, constrained to **4 distinct sizes** and **2 weights** (`400` Regular, `600` Semibold) so every screen scans effortlessly without visual noise.

- **Values Larger Than Labels**: Quantitative values (`2h 43m`, `8.2 days/mo`) use `display-mobile` (`28px` / `600`) and clearly dominate their metadata labels (`label-sm`, `12px`).
- **Tabular Numerals**: Apply `tabular-nums` to all countdowns, schedule times, zone numbers (`6.2`), report counts (`0 flowing · 0 dry`), and BS/AD dates.
- **Bilingual Pairing**: Devanagari route names (`जावलाखेल, पुल्चोक...`) use generous line-height (`1.45`–`1.5`) so matras and conjuncts never clip. Paired `BS + AD` dates (`१२ पौष २०८३ · 28 Dec 2026`) render quietly as `label-sm` metadata—never inside noisy pills.

```yaml
typography:
  display-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 34px
    letterSpacing: -0.3px
  title-md-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
  body-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 21px
  label-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
```

---

## Layout & Spacing

Mobile-first `390 × 844px` viewport built on a strict **4/8-pt grid** with relationship-based spacing:
- **Tight Grouping (`4–8px`)**: Related metadata (area name + zone `6.2`, Nepali time + English time).
- **Card Internal Padding (`16–20px`)**: Generous breathing room inside schedule, notice, and insight cards.
- **Section Separation (`24–32px`)**: Clear vertical rhythm between distinct functional blocks.
- **Ergonomics & Thumb Zone**: Every tappable control (buttons, chips, icon actions, nav tabs) meets **`48 × 48px` minimum touch target** (`min-h-12`) with **`>= 8px` gap** between adjacent targets. Primary 1-tap `Water flowing` / `Dry tap` actions sit in a clean 2-column grid within easy thumb reach.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 20px
  section: 24px
  section-lg: 32px
  page-margin: 16px
```

---

## Elevation & Depth

Flat neutral surfaces with **tonal separation and 1px hairline dividers** (`outline-variant`). No drop shadows on cards, no blurred glass headers, and no glowing accents. Bottom sheets use a clean surface step (`surface-container`) with a subtle top border and dim scrim behind them.

---

## Shapes

Clean Material Civic geometry: `16px` (`lg`) on primary cards, `12px` (`md`) on action buttons and input fields, `8px` (`DEFAULT`) on icon badges, and `9999px` (`full`) reserved for compact area/filter chips and progress bars.

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  full: 9999px
```

---

## Motion & Micro-interaction

Fast, understated state feedback with zero decorative looping animations. Honours `prefers-reduced-motion`.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

---

## Voice & Content Strategy

- **Bilingual Clarity**: Support English and नेपाली seamlessly. Keep KUKL street/route names and Nepali time windows authentic (`बेलुका ८ बजे देखि राति ११ बजे सम्म`) paired with concise English equivalents (`8:00 PM – 11:00 PM`).
- **Action-Oriented Labels**: Use concrete, scannable labels (`Water flowing`, `Dry tap`, `Manage saved areas`, `Call branch`). Never use generic `OK` or `Submit`.
- **Empty, Offline & Error States**: State clearly what is missing or offline (e.g., `"No saved areas yet — pick your neighborhood to see KUKL schedules"` or `"Offline mode — showing last synced schedules"`), always offering one clear next action.

---

## Navigation & Information Architecture (Hybrid)

Combines **Direction A's** clean Material Civic cards with **Direction B's** streamlined 4-tab dock and top-bar Settings gear:

- **Top App Bar (Persistent on Root Tabs)**:
  - **Left**: `app_icon.svg` mark + `Pani Aayo!` / current tab title.
  - **Right**: At most one contextual action (e.g., `refresh` on Today, `EN · ने` toggle) + **Settings gear icon** (`48×48px`) navigating to *Alerts & Settings*.
- **Bottom Navigation Dock (4 Non-Wrapping Tabs at 390px)**:
  1. **Today**: *My Water* schedules, saved area chip, next-supply countdown bar, 1-tap crowd tap reports, *Manage Saved Areas* sheet, *Schedule Detail*.
  2. **Map**: *Explore* OSM map, bilingual EN/नेपाली search, branch filter chips, *Area Preview* sheet, *Area Schedule Detail*.
  3. **Notices**: Segmented control (`Notices` / `Helplines` — short, non-wrapping at `390px`), *Citizen Notices* feed, *Notice Detail*, *Helplines & Tankers* one-tap dialer.
  4. **Stats**: *Reliability Insights* with 3-segment switch (`Branches` / `My Area` / `Changes`), Dry vs Monsoon comparison bars.
- **Secondary Flows (No Bottom Dock)**:
  - *Onboarding* (2-step Welcome + Location Setup, back/skip controls).
  - *Alerts & Settings* (reached from top-bar Settings gear, with back button).
  - *What's New* modal sheet & *Changelog History* (reached from Settings).

---

## Component Specifications

1. **Status Hero Card**: `surface-container` (`rounded-lg`, `p-5`), quiet `Next supply` + `१२ पौष २०८३ · 28 Dec 2026` header row, `28px` `tabular-nums` countdown dominating the time window, and a `6px` supply-window progress bar (`primary` on `surface-container-high`).
2. **Schedule Route Card**: `surface-container` (`rounded-lg`, `p-4`), Devanagari route heading (`16px` semibold), `Lalitpur · 6.2` metadata, hairline-separated Nepali + English time window, quiet crowd count (`0 flowing · 0 dry (6h)`), and a 2-column `48px`-tall action grid.
3. **1-Tap Crowd Action Buttons**: `min-h-12` (`48px`), `rounded-md` (`12px`), `gap-2` (`8px`). `Water flowing` uses `water-flowing` (`#0B6E99`) + `on-water-flowing` (`#FFFFFF`) with `water_drop` icon; `Dry tap` uses `dry-tap` + `on-dry-tap` + `dry-tap-border` with `water_do` icon.
4. **Saved Area Chip & Manage Action**: Compact `min-h-12` chip showing `location_on` + area name + zone (`Jawalakhel 6.2`), paired with a `Manage saved areas` text action on the right.
5. **Segmented Control & Filter Chips**: `min-h-12` outer track (`surface-container`, `1px` `outline-variant` border) with short non-wrapping labels (`Notices` / `Helplines`, `Branches` / `My Area` / `Changes`).
6. **Bottom Sheets**: `surface-container` with `24px` top radius, drag handle (`32×4px`), `16px` horizontal padding, and `48px` primary action at the bottom.
7. **Dry vs Monsoon Comparison Bars**: Paired horizontal `8px` bars (`primary` for Monsoon, `primary-muted` / `on-surface-variant` for Dry season) with right-aligned `tabular-nums` values.
8. **Notice & Helpline Cards**: Clean `surface-container` cards (`p-4`) with quiet category/branch metadata, readable body copy, and a `48×48px` one-tap phone action on Helpline rows.
9. **Empty / Offline / Error Banner**: Single-line icon + concise explanation + inline retry or action button, using `surface-container-high` with `1px` `outline` border.
