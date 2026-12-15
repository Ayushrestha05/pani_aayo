---
type: adr
id: ADR-004-
title: Material Expressive + Dynamic Color
status: accepted
date: 2026-12-14
---

# ADR-004-: Material Expressive + Dynamic Color

## Context
See pani_vault/02-Architecture and pani_vault/01-Product/Vision-and-Roadmap.

## Decision
Material 3 Expressive with water-teal #0B6E99 seed fallback; DynamicColorBuilder opt-in in Settings replaces the scheme with system Material You, and PaniSemanticColors (ThemeExtension) is harmonized onto either scheme.

## Consequences
Keeps Phase 0 shippable without Firebase/store accounts; seams (API contract, service interfaces) allow swapping implementations without UI changes.
