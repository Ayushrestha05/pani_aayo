---
type: feature
id: M10
title: Home Screen Widget
status: implemented
priority: P2
layer: widget
---

# M10 — Home Screen Widget

Phase 2 Android/iOS widget showing next window for saved area (home_widget).

## Backend refs
F07

## Dependencies
- [[02-Architecture/API-Contract]]
- [[02-Architecture/Offline-Storage]]


## iOS WidgetKit follow-up

Android is implemented: Dart `HomeWidgetService` (writes `widget_area`/`widget_branch`/`widget_date`/`widget_time`/`widget_countdown`/`widget_updated_at` via `home_widget`, calls `updateWidget(androidName: 'PaniAayoWidgetProvider')` whenever schedules refresh or background sync completes) + Kotlin `PaniAayoWidgetProvider : HomeWidgetProvider` + `res/layout/pani_aayo_widget.xml` + `res/xml/pani_aayo_widget_info.xml`, registered in `AndroidManifest.xml`.

On macOS (Xcode required — not available on the Linux dev host): add a WidgetKit App Extension target, create an App Group shared between app and extension, call `HomeWidget.setAppGroupId(...)` in Dart, implement the extension's `TimelineProvider` reading the same keys, and set `updateWidget(iOSName: ...)` in `HomeWidgetService`. No Dart changes beyond the app-group id should be needed.
