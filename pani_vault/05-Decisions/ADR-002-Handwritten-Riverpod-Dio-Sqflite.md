---
type: adr
id: ADR-002-
title: Handwritten Riverpod + Dio + sqflite
status: accepted
date: 2026-12-14
---

# ADR-002-: Handwritten Riverpod + Dio + sqflite

## Context
See pani_vault/02-Architecture and pani_vault/01-Product/Vision-and-Roadmap.

## Decision
State, networking, and persistence are hand-written (Riverpod Notifier/AsyncNotifier, Dio, sqflite + SharedPreferences) with zero build_runner/codegen. Explicit models and SQL keep the scaffold auditable and dependency-light; revisit only if boilerplate measurably hurts.

## Consequences
Keeps Phase 0 shippable without Firebase/store accounts; seams (API contract, service interfaces) allow swapping implementations without UI changes.
