# Fleet Tracker

**See every vehicle in your fleet on one live map, then replay where each one went.**

![Flutter](https://img.shields.io/badge/Flutter-3.38-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.10-0175C2?logo=dart)
![License: MIT](https://img.shields.io/badge/License-MIT-green)
![Tests](https://img.shields.io/badge/tests-394%20passing-2DA44E)
<!-- After pushing to GitHub, add the live CI badge:
![CI](https://github.com/<owner>/<repo>/actions/workflows/ci.yml/badge.svg) -->

## The problem

Fleet admins need to know, at a glance, which vehicles are driving, which are parked and which have gone silent, and to answer "where was this truck this morning?" without calling the driver. Fleet Tracker shows the whole fleet live on a map, colour-coded by status, and replays any vehicle's route for any day. A built-in simulator runs the full experience with no backend.

## Features

| Live map (F1) | Vehicle detail (F2) | Route replay (F3) |
|---|---|---|
| ![Live map](docs/screenshots/02_live_map.png) | ![Vehicle detail](docs/screenshots/03_vehicle_detail.png) | ![Route replay](docs/screenshots/04_route_replay.png) |
| Every active vehicle as a marker. Colour **and** icon show status; the arrow points to the heading. Only the marker layer redraws on each update. Tested with 500 markers. | One tap on a marker opens a bottom sheet with speed, battery and last seen, updating live. Swipe down to close. | Pick a vehicle and a range (today, last 24 h, any date). Play, pause, scrub and change speed (60× / 300× / 1200×). Shows distance, trips and stops. |

| Simulator (F4) | Dark mode | Login |
|---|---|---|
| ![Settings](docs/screenshots/05_settings.png) | ![Dark mode](docs/screenshots/06_live_map_dark.png) | ![Login](docs/screenshots/01_login.png) |
| 10 to 500 virtual vehicles driving around Jakarta. Turn it on or off in Settings. Lives in `lib/simulator/`, separate from production code. | Light, dark or system theme. Map tiles are darkened too. | Demo login when no API is configured. The token is kept in the OS keystore. |

Also included:

- **Geofencing (F5):** draw circle or polygon zones in the Zones tab. Vehicles entering or leaving a zone trigger one event per crossing, shown on the map and logged under Today. A 25 m buffer at the edge stops GPS jitter from firing repeated events.
- **Trip and stop detection (F6):** a pure-Dart algorithm with tests. Its output feeds the replay summary and the daily report.
- **Daily report (F7):** distance, active time, trips, stops and average speed for every vehicle on any of the last 90 days, with fleet totals. Tap a vehicle to replay its day, or export the report as CSV through the share sheet. Opens from the History tab.
- **Export and share a route:** from the History tab, export the route on screen as **GPX** (Google Earth, OsmAnd, Strava, QGIS) or **GeoJSON** (web maps, GIS, scripts) through the share sheet. With a fleet server, create a **share link** that stops working after 1 hour, 24 hours or 7 days, for someone without an account. (Share links need the server, so the demo hides them.)
- **Admins and drivers:** two kinds of account, each with its own sign in and its own app. Admins get the map, history, report, zones and fleet settings. Drivers sign in from **Sign in as driver**, choose their vehicle from a searchable list, and see only their shift. The server's role decides which app opens, and an account used on the wrong sign in is turned away.
- **Driver mode:** turns a phone into a vehicle's tracker for the length of a shift. GPS fixes are thinned on the device, queued in Drift and uploaded in batches, so nothing is lost offline or after a restart, and failed uploads retry with backoff. On Android and iOS it keeps sending in the background (a foreground-service notification on Android, the blue indicator on iOS), only while on shift and only after its own explanation. With the simulator on, the phone takes over that vehicle on the live map.
- **Destinations and route (driver):** the drive screen shows a map with the driver's position, every destination of the shift (numbered, ticked when reached) and the road route to the next one, with distance and time. Below it, the next stop and the full list with coordinates. Stops come from the fleet (planned by an admin with **Assign stops**, or in the demo a delivery round from the simulator); drivers can add their own on a map. Arrival is detected from GPS within 75 m, and the route is planned again when the driver strays. Routing uses an OSRM server; without one it falls back to a straight line.
- **Assign stops (admin):** from a vehicle's detail sheet, plan its stops for today or a later day: add them on a map, drag them into visiting order, remove, save. The driver of that vehicle receives the round as their destinations. Unsaved changes are confirmed before they are dropped.
- **Privacy:** location permission is requested only after an in-app explanation, and background location only when a driver starts a shift. Cached history is deleted after a configurable retention window (30 days by default).
- **Localization:** English and Bahasa Indonesia, following the device language.

## Demo

There is no hosted build. Running locally takes about a minute and needs no backend:

```bash
flutter pub get
flutter run            # any emulator, device or desktop
```

Sign in with **Use demo account**:

- **Admin** (the main sign in): `admin@fleet.test` / `fleet123`.
- **Driver** (tap **Sign in as driver**): `driver@fleet.test` / `driver123`, then pick a vehicle and **Start shift**. That simulated vehicle then follows your phone on the admin's map.

The simulator is on by default. See [docs/SIMULATOR.md](docs/SIMULATOR.md) to change the number of vehicles or run a 500-vehicle stress test.

## Architecture

Clean Architecture in three layers per feature. Dependencies point inward only, and a test (`test/architecture/dependency_rule_test.dart`) fails the build if a domain file imports Flutter, a database or a network package.

```mermaid
flowchart LR
  subgraph Presentation
    P[Pages & widgets] --> C[Riverpod controllers]
  end
  subgraph Domain["Domain (pure Dart)"]
    U[Use cases] --> R[Repository interfaces]
  end
  subgraph Data
    RI[Repository impls] --> DS[Data sources]
  end
  C --> U
  RI -. implements .-> R
  DS --> WS[(WebSocket)]
  DS --> API[(REST API)]
  DS --> DB[(Drift / SQLite)]
  DS --> SIM[[Fleet simulator]]
  DS --> GPS[(geolocator)]
```

- Repositories return `Either<Failure, T>`. `Failure` is a sealed class, so the UI must handle every case with a user-friendly message.
- The simulator implements the **same data source interfaces** as the WebSocket and REST clients, so nothing above the data layer can tell them apart.

Details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) · Decisions: [docs/DECISIONS.md](docs/DECISIONS.md)

## Tech stack

| Package | Why |
|---|---|
| `flutter_riverpod` + `riverpod_generator` | Compile-safe DI and state in one tool. Providers can be overridden in tests. ([ADR-001](docs/DECISIONS.md#adr-001-state-management-riverpod-with-code-generation)) |
| `go_router` | Declarative routes, an auth redirect guard and `StatefulShellRoute` so each tab keeps its state. |
| `flutter_map` + `latlong2` | OpenStreetMap tiles, so no API key, billing account or Google Play Services. ([ADR-002](docs/DECISIONS.md#adr-002-maps-flutter_map-with-openstreetmap-tiles)) |
| `geolocator` | Location permission states and the current position, behind a repository. |
| `web_socket_channel` | Live position stream. Wrapped in an interface so MQTT can replace it. ([ADR-005](docs/DECISIONS.md#adr-005-realtime-transport-websocket-behind-an-interface)) |
| `dio` | REST calls for login, the vehicle list and route history. One interceptor adds the auth token, and errors are mapped in a single place. ([ADR-010](docs/DECISIONS.md#adr-010-http-client-dio)) |
| `drift` + `drift_flutter` | Typed SQLite for the offline route cache and settings. ([ADR-003](docs/DECISIONS.md#adr-003-local-storage-drift-sqlite)) |
| `flutter_secure_storage` | Session token in Keychain / Android Keystore, never in SharedPreferences. |
| `freezed` + `json_serializable` | Immutable DTOs and JSON mapping without hand-written boilerplate. |
| `fpdart` | `Either` for explicit, typed error handling in the domain. |
| `intl` + `flutter_localizations` | ARB-based localization (en, id). No UI text is hard-coded. |
| `mocktail`, `flutter_test`, `integration_test` | Mocks without codegen, plus widget and end-to-end tests. |

## Getting started

**Prerequisites:** Flutter **3.38+** (Dart 3.10+). For Android builds you also need JDK 17 and the Android SDK.

```bash
git clone <this repo> && cd fleet_tracker
flutter pub get
flutter run --flavor dev --dart-define-from-file=env/dev.env
```

### Flavors

| Flavor | Android app ID | iOS bundle ID | App name | Env file | Banner |
|---|---|---|---|---|---|
| `dev` | `com.hadifahriza.fleet_tracker.dev` | `com.hadifahriza.fleetTracker.dev` | Fleet Tracker Dev | `env/dev.env` (committed, offline defaults) | DEV |
| `staging` | `…fleet_tracker.stg` | `…fleetTracker.stg` | Fleet Tracker Staging | `env/staging.env` (copy from `.example`) | STAGING |
| `prod` | `com.hadifahriza.fleet_tracker` | `com.hadifahriza.fleetTracker` | Fleet Tracker | `env/prod.env` (copy from `.example`) | none |

- Flavors install side by side, so dev and prod can sit on the same phone.
- `default-flavor: dev` in `pubspec.yaml` means a plain `flutter run` also works, as dev.
- Windows, Linux and web have no native flavors. Pass only `--dart-define-from-file`; the Dart code still sees `dev`.
- **VS Code:** `.vscode/launch.json` has ready-made Run & Debug entries for every flavor and build mode, the integration test and the unit tests.

```bash
cp env/staging.env.example env/staging.env   # then fill in the real URLs
flutter run --flavor staging --dart-define-from-file=env/staging.env
flutter build apk --release --flavor prod --dart-define-from-file=env/prod.env
```

### Configuration

Keys in `env/<flavor>.env` (all optional; defaults shown):

| Key | Default | Effect |
|---|---|---|
| `API_BASE_URL` | *(empty)* | REST backend. Empty means demo login, so no server is needed. |
| `WS_URL` | *(empty)* | WebSocket for live positions. Used when the simulator is off. |
| `TILE_URL` | OSM standard tiles | Map tile template. |
| `ROUTING_URL` | public OSRM demo server | Road routing for the driver's route. Empty means straight lines only (no position is sent for routing). Self-host for production. |
| `DEMO_EMAIL` / `DEMO_PASSWORD` | `admin@fleet.test` / `fleet123` | Demo admin account. |
| `DEMO_DRIVER_EMAIL` / `DEMO_DRIVER_PASSWORD` | `driver@fleet.test` / `driver123` | Demo driver account. |
| `SIMULATOR_ENABLED` | `true` | Simulator state on first launch. |
| `SIMULATOR_VEHICLE_COUNT` | `50` | Simulated vehicles on first launch. |
| `LOCATION_RETENTION_DAYS` | `30` | Cached history older than this is deleted on startup. |

Generated code (`*.g.dart`, `*.freezed.dart`, localizations) is committed, so the commands above are all you need. After changing a model, provider or table, regenerate with:

```bash
dart run build_runner build --force-jit
```

## Project structure

```
lib/
├── main.dart, bootstrap.dart, app.dart   # startup: load DB, settings, session; then runApp
├── core/            # config, error (Failure), network, location, database, theme, router, utils, widgets
├── features/
│   ├── auth/        # login, session in secure storage
│   ├── vehicles/    # fleet registry, status styling
│   ├── tracking/    # live map (F1), detail sheet (F2), device location
│   ├── routes_history/  # replay (F3), trip & stop detection (F6), retention
│   ├── geofence/    # zones, enter/exit detection and log (F5)
│   ├── reports/     # daily report and CSV export (F7)
│   ├── driver/      # driver mode: shift, GPS, offline queue, destinations, routing
│   ├── dispatch/    # admin: assign stops to a vehicle for a day
│   └── settings/    # simulator toggle, theme, privacy
│       └── <feature>/{data,domain,presentation}/ + <feature>_providers.dart (DI)
├── simulator/       # fake backend for demos (F4), never imported by features
└── l10n/            # app_en.arb, app_id.arb
env/                 # dev.env (committed) + staging/prod examples, one per flavor
docs/                # architecture, ADRs, UI guide, simulator, contributing
test/                # unit + widget tests, mirrors lib/
integration_test/    # login → live map flow; screenshot generator
```

## Running tests

```bash
flutter test                                   # 394 unit + widget tests
flutter test integration_test -d <device-id>   # end-to-end login → live map
```

Coverage of the test suite:

- **Unit:** every use case, the trip-detection algorithm (with sample tracks), replay interpolation, geofence containment and enter/exit detection, the daily report totals, CSV encoding (quoting, formula injection), GPX and GeoJSON encoding, share link parsing, sign in by role (wrong account type, unknown roles), driver-mode GPS thinning, queue flushing and upload backoff, the driver-mode controller (restore, record, retry), destinations (next stop, arrival radius, when to plan again, straight-line fallback, the itinerary controller), OSRM and stops parsing, the simulator's delivery rounds and assigned rounds, stop assignment (past days, unnamed stops, the daily limit, reordering), live-stream reconnect and backoff, the simulator, DTO parsing, repository error mapping and the Dio API client (auth header, status and timeout mapping).
- **Database:** Drift storage for zones, events, the driver's shift, the upload queue and the destinations on in-memory SQLite, including the migrations up to v4.
- **Widget:** the vehicle detail sheet (contents, swipe to dismiss), the live map (500 markers, tap to open, empty and error states), the admin and driver sign in (wrong account type, vehicle search by plate), the geofence form and Zones tab, the daily report screen (day navigation, error and empty states, export, tap to replay), the route export and share link menu, the stop editor (add on the map, remove, save, day change, unsaved changes, load and save errors), and the drive screen (starting with and without background access, blocked location, upload problems, Send now, End shift, destinations with coordinates, the route, Arrived, adding and removing own stops).
- **Routing:** which screens each role may reach, and both roles end to end through the real router (admin tabs; driver sign in → vehicle → drive screen → end shift → sign out).
- **Architecture:** the domain layer stays free of Flutter, network and database imports.

CI ([.github/workflows/ci.yml](.github/workflows/ci.yml)) runs format check, `flutter analyze`, tests and a release APK build on every pull request.

## Roadmap

- [x] **MVP:** live map, detail sheet, route replay, simulator, trip/stop detection
- [x] **F5 Geofencing:** circle and polygon zones with enter/exit events, one event per transition
- [x] **F7 Daily report:** distance, active time, stops and average speed per vehicle, with CSV export (built on F6)
- [x] **Driver mode:** send this device's GPS, with an offline queue in Drift and background location ([ADR-004](docs/DECISIONS.md#adr-004-background-location-foreground-only-in-the-mvp))
- [x] **Driver destinations:** assigned and own stops, arrival detection, road route to the next stop (OSRM, [ADR-016](docs/DECISIONS.md#adr-016-driver-routes-from-an-osrm-server))
- [x] **Live reconnect:** a dropped WebSocket reconnects with exponential backoff while the map keeps the last positions ([ADR-005](docs/DECISIONS.md#adr-005-realtime-transport-websocket-behind-an-interface))
- [x] **Assign stops:** admin screen to plan a vehicle's stops for a day, which its driver receives ([ADR-017](docs/DECISIONS.md#adr-017-admins-assign-stops-through-the-endpoint-drivers-read))
- [x] **Route export and share links:** GPX and GeoJSON export, and time-limited links made by the fleet server ([ADR-018](docs/DECISIONS.md#adr-018-track-export-as-gpx-and-geojson-share-links-made-by-the-server))

## Contributing and license

Contributions are welcome. Read [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) for branch naming, Conventional Commits and the PR checklist.

Released under the [MIT License](LICENSE). Map data © OpenStreetMap contributors.
