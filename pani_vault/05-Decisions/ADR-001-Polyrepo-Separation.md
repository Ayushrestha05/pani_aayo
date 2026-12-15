---
type: adr
id: ADR-001-
title: Polyrepo Separation
status: accepted
date: 2026-12-14
---

# ADR-001-: Polyrepo Separation

## Context
See pani_vault/02-Architecture and pani_vault/01-Product/Vision-and-Roadmap.

## Decision
The app lives in its own repo (pani_aayo) consuming nepal_water_distribution's /v1/* API over HTTP, rather than as a folder in the backend repo. Independent release cadence, store signing, and mobile toolchain; API contract in pani_vault/02-Architecture/API-Contract.md is the seam.

## Consequences
Keeps Phase 0 shippable without Firebase/store accounts; seams (API contract, service interfaces) allow swapping implementations without UI changes.
