# UI Guide

**The map is the screen.** Everything else floats above it, slides up from the bottom, or lives one tab away. Each element has to earn its place.

## Principles

1. **One main screen.** The live map. Details open in a bottom sheet, and other areas are bottom-nav tabs (3 today, 4 max).
2. **Two accents.** Blue for actions and selection, plus the status set. Everything else is neutral.
3. **Status is never colour alone.** Each status has its own icon *shape*. A colour-blind user or a greyscale screenshot still reads it.
4. **Space is deliberate.** Cards have no shadows; separation comes from surface tone and a 1 px border.
5. **One-thumb reach.** Primary actions (locate, play, view history) sit in the bottom half.
6. **Light and dark from day one.** Dark mode darkens map tiles too.

## Colour

Defined in `lib/core/theme/app_colors.dart`. The Material 3 `ColorScheme` is built from these in `app_theme.dart`.

| Token | Light | Dark | Used for |
|---|---|---|---|
| `primary` | `#1F6FEB` | `#4493F8` | Buttons, selection, route polyline, my-location dot |
| `success` | `#2DA44E` | same | Status **moving** |
| `warning` | `#D29922` | same | Status **idle**, detected stops |
| `offline` | `#8C959F` | `#6E7681` | Status **offline**. Grey because it means "unknown", not "bad" |
| `danger` | `#CF222E` | `#F85149` | Errors only |
| background | `#F6F8FA` | `#0D1117` | Scaffold |
| surface | `#FFFFFF` | `#161B22` | Cards, sheets, nav bar |
| text | `#1F2328` | `#E6EDF3` | Body text |
| muted text | `#656D76` | `#8D96A0` | Captions, labels |

Contrast (WCAG AA, 4.5:1 for body text): `#1F2328` on `#FFFFFF` ≈ 15.8:1 and muted `#656D76` on `#FFFFFF` ≈ 5.3:1. Status colours are always paired with an icon and are never used as the text colour for body copy.

## Status

| Status | Colour | Icon | Rule |
|---|---|---|---|
| Moving | green | ➤ `navigation` (rotated to heading) | speed ≥ 3 km/h |
| Idle | amber | ⏸ `pause` | speed < 3 km/h |
| Offline | grey | ☁̸ `cloud_off` | no report for > 5 min |

Implemented once in `features/vehicles/presentation/vehicle_status_style.dart`.

## Typography

One family (the platform default: Roboto on Android, SF on iOS) and three roles:

| Role | Style | Example |
|---|---|---|
| Title | `titleMedium` | Vehicle name, metric values, section titles |
| Body | `bodyMedium` | Messages, list items |
| Caption | `bodySmall` | Plate number, metric labels, section headers |

The login hero uses `headlineSmall` once. All text follows the system text scale.

## Spacing and shape

`lib/core/theme/app_spacing.dart`: an 8-point scale (`4 · 8 · 16 · 24 · 32`) and one corner radius (`12`, or `24` for the top of bottom sheets).

## Components

| Component | File | Notes |
|---|---|---|
| `StatusPanel` | `core/widgets/status_panel.dart` | The only loading/empty/error component: icon, one title, one sentence, at most one action |
| `BaseMap` | `core/widgets/base_map.dart` | OSM tiles, dark-mode tile filter, attribution, rotation disabled |
| `VehicleMarker` | `tracking/presentation/widgets/vehicle_marker.dart` | 28 dp dot inside a 48 dp hit area |
| `FleetStatusBar` | `tracking/presentation/widgets/fleet_status_bar.dart` | Floating count per status |
| `VehicleDetailSheet` | `tracking/presentation/widgets/vehicle_detail_sheet.dart` | Modal sheet with drag handle; swipe down to close |
| `VehicleStatusChip` | `vehicles/presentation/widgets/vehicle_status_chip.dart` | Icon + label |
| `ReplayPanel` | `routes_history/presentation/widgets/replay_panel.dart` | Summary, play/pause, scrubber, speed |

Material 3 widgets are used as-is wherever possible (NavigationBar, SegmentedButton, DropdownMenu, Slider).

## Navigation

```
Login ──(signed in)──▶ ┌ Map ───────┐  tap marker ▶ Detail sheet ─▶ "View route history"
                       │ History    │◀──────────────────────────────────────┘ (pre-selects vehicle)
                       └ Settings ──┘  sign out ▶ Login
```

- `go_router` redirect: no session → `/login`; session on `/login` → `/map`.
- `StatefulShellRoute.indexedStack`: switching tabs keeps the map camera and replay position.

## Screen states

Every screen covers loading, empty and error, each with **one** fixing action:

| Screen | Loading | Empty | Error |
|---|---|---|---|
| Live map | "Connecting to your fleet…" | "No vehicles reporting" → *Turn on simulator* / *Try again* | message → *Try again*, or *Turn on simulator* when nothing is configured |
| History | "Loading route…" | No vehicle picked → explanation (the picker sits right above). No data → *Show last 24 h* | message → *Try again* / *Turn on simulator* |
| Login | spinner in button | — | inline message under the form |
| My location | — | — | snackbar → *Turn on location* / *Open settings* |

## Accessibility checklist

- [x] Touch targets ≥ 48 × 48 dp (markers, icon buttons, speed toggle)
- [x] Semantic labels on markers (`"Truk 001, Moving"`), status counts and the replay slider
- [x] Status readable without colour (icon shapes)
- [x] Text follows the system text scale; layouts scroll instead of clipping
- [x] AA contrast for text in both themes
