---
type: adr
id: ADR-003-
title: Flutter Map (OSM)
status: accepted
date: 2026-12-14
---

# ADR-003-: Flutter Map (OSM)

## Context
See pani_vault/02-Architecture and pani_vault/01-Product/Vision-and-Roadmap.

## Decision
Maps use flutter_map + latlong2 with OpenStreetMap tiles, matching the backend's OSM geocoding (same coordinates/names) and avoiding Google Maps keys/cost. Tile usage policy applies; swap tile URL/provider if needed.

## Consequences
Keeps Phase 0 shippable without Firebase/store accounts; seams (API contract, service interfaces) allow swapping implementations without UI changes.
