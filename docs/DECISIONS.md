# Architecture Decision Records

Short records of the choices that shape the codebase. Each one gives the context, the decision and what it costs. New packages must be justified here before they are added (see [CONTRIBUTING](CONTRIBUTING.md)).

---

## ADR-001: State management: Riverpod with code generation

**Context.** The app needs dependency injection (swapping simulator ↔ WebSocket at runtime), async state (streams, futures) and easy test overrides.

**Decision.** `flutter_riverpod` 3 with `riverpod_generator`. Riverpod providers also serve as the DI container, so no separate `get_it` is needed.

**Why not the alternatives?**
- *Bloc:* explicit and testable, but a stream-of-positions map needs a lot of event/state boilerplate, and DI would still need another tool.
- *Provider / get_it:* no compile-time safety for dependencies and no built-in async states.

**Consequences.** One tool for DI and state. `overrideWithValue` makes widget and integration tests simple. In exchange, codegen must be re-run after provider changes, and the team needs to learn Riverpod 3 (for example, `select` lives in `flutter_riverpod`, not in `riverpod_annotation`).

---

## ADR-002: Maps: flutter_map with OpenStreetMap tiles

**Context.** The app needs a map with hundreds of custom markers, polylines and a dark theme, and the project should run for anyone who clones it.

**Decision.** `flutter_map` + `latlong2` with OSM raster tiles. The tile URL is configurable (`TILE_URL`).

**Why not google_maps_flutter?** It needs an API key, a billing account and Play Services. Its markers are bitmaps, so a rotating, status-coloured Flutter-widget marker means rasterising images per state. It also doesn't run in widget tests.

**Consequences.** No keys, markers are plain widgets, and maps work in tests (tiles are disabled there). The public OSM tile servers have a [usage policy](https://operations.osmfoundation.org/policies/tiles/) that is fine for development and demos but not for production traffic. Point `TILE_URL` at a paid or self-hosted provider for production.

---

## ADR-003: Local storage: Drift (SQLite)

**Context.** Route history needs range queries (`vehicle_id = ? AND recorded_at BETWEEN ? AND ?`), bulk inserts and deletes by age.

**Decision.** Drift with a composite primary key `(vehicle_id, recorded_at)` and an index on `recorded_at`. Settings use a small key/value table in the same database.

**Why not Hive / Isar / shared_preferences?** Range queries and bulk deletes are what SQL is for. Drift gives type-safe queries and migrations. Isar's maintenance status is uncertain.

**Consequences.** The schema is versioned (`schemaVersion = 1`). Re-caching the same range is idempotent (insert-or-update on the primary key). Web is not a target: it would need Drift's WASM assets.

---

## ADR-004: Background location: foreground only in the MVP

**Context.** The MVP serves fleet admins watching the map. Sending a driver's position in the background brings OS-specific complexity: an Android foreground service and notification, iOS "Always" permission review, and battery cost.

**Decision.** The MVP uses location only in the foreground, to centre the map on the user. It declares only `ACCESS_FINE/COARSE_LOCATION` (Android) and `NSLocationWhenInUseUsageDescription` (iOS). An in-app explanation is always shown **before** the OS prompt.

**Plan for driver mode.**
1. Explain why location is needed → request *while in use*.
2. Explain background use separately → request *always* only when the driver starts a shift.
3. Android: a foreground service with a persistent notification (via geolocator's `AndroidSettings.foregroundNotificationConfig`).
4. Queue samples in Drift while offline and flush in batches.
5. Send only while signed in and on shift.

**Consequences.** No store-review risk in the MVP. Driver mode is a separate, explicit milestone.

**Update: driver mode built.** The plan above is now implemented, and background location is used **only while a driver is on shift**:
- Android declares `ACCESS_BACKGROUND_LOCATION`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_LOCATION` and `WAKE_LOCK`. geolocator asks for background access only once *while in use* is already granted, which matches steps 1–2; on Android 11+ that second request opens the system screen where the driver picks "Allow all the time".
- iOS declares `NSLocationAlwaysAndWhenInUseUsageDescription` and the `location` background mode, and shows the blue status-bar indicator while on shift.
- Admins who never start a shift are never asked for background access.
- `POST_NOTIFICATIONS` is not requested, to avoid another permission package. On Android 13+ the shift keeps running either way; its notification appears in the drawer only if the user allows notifications for the app.
- Store review now needs a background-location justification (Play's declaration form, App Review notes): "drivers report their vehicle's position during a shift they start and end themselves".
- Windows and other desktops have no background mode; driver mode there works while the app is open.

---

## ADR-005: Realtime transport: WebSocket behind an interface

**Context.** The spec allows WebSocket or MQTT.

**Decision.** `TrackingRemoteDataSource` is the interface. `WebSocketTrackingDataSource` (`web_socket_channel`) is the real implementation, and `FleetSimulator` is the demo one.

**Consequences.** Switching to MQTT means adding one class and one line in `tracking_providers.dart`. Each `watchPositions()` call is one connection; a drop ends it with `NetworkException`. `TrackingRepositoryImpl` owns the reconnect policy, so it works the same for any transport: it emits one `NetworkFailure`, waits 1 s, 2 s, 4 s … up to 30 s (±20% jitter) and connects again, reading the token afresh. The backoff resets once a connection delivers data. A close code of 1008, 4001 or 4401 means the token was refused and ends the stream as an expired session. While reconnecting, the map keeps the last positions and shows a **Reconnecting…** banner instead of the error panel.

---

## ADR-006: Errors as values with fpdart's Either

**Decision.** Repositories return `Either<Failure, T>`. `Failure` is a `sealed class` in `core/error`. Every repository wraps its calls in `guard()`, which maps data-layer exceptions to failures in one place.

**Consequences.** Error paths are visible in signatures, and adding a `Failure` subtype forces the UI mapping to be updated (exhaustive switch). Inside Riverpod providers a `Left` is rethrown so it shows up as `AsyncError(failure)`.

---

## ADR-007: Configuration via `--dart-define-from-file`

**Decision.** Settings are read with `String.fromEnvironment` and supplied through `--dart-define-from-file=env/<flavor>.env` (one file per flavor, see ADR-011). No `flutter_dotenv`.

**Why.** Flutter supports `.env` files natively. It's one dependency fewer, the values are compile-time constants, and no file is bundled as an asset. Every key has a default, so a plain `flutter run` works.

---

## ADR-008: The simulator is a data source, not a mode

**Decision.** `FleetSimulator` implements `TrackingRemoteDataSource`, `VehicleRemoteDataSource` and `RouteHistoryRemoteDataSource`. It lives in `lib/simulator/` and is referenced only from the DI files.

**Consequences.** Domain and presentation code have no `if (simulator)` branches. The demo exercises the real repositories, use cases and UI.

---

## ADR-009: Commit generated code

**Decision.** `*.g.dart`, `*.freezed.dart` and the generated localizations are committed and marked `linguist-generated` in `.gitattributes`.

**Why.** The deliverable must run with one command after setup. With the current toolchain (Flutter 3.38 / build_runner 2.15), build_runner's AOT compile fails on packages with build hooks (`sqlite3`), so the documented command is `dart run build_runner build --force-jit`.

---

## ADR-010: HTTP client: Dio

**Context.** Login, the vehicle list and route history go over REST. Every authenticated call needs the bearer token, and every transport error must become a data-layer exception that `guard()` can map.

**Decision.** `dio`, wrapped in `core/network/api_client.dart`:
- `AuthInterceptor` adds `Authorization: Bearer <token>` to every request, except calls that opt out with `auth: false` (login).
- `BaseOptions` sets connect, send and receive timeouts (15 s) and JSON as the default.
- `mapDioException` maps errors: 401 → `UnauthorizedException`, other bad statuses → `ServerException(code)`, and timeouts, connection or certificate errors and cancellations → `NetworkException`.
- Data sources depend on `ApiClient`, never on `Dio` directly.

**Why not `package:http`?** It has no interceptors, so the auth header and error mapping would be repeated or hand-built around every call. Its timeouts also cover only the whole request. Dio's `HttpClientAdapter` lets tests answer requests without a server (`test/core/api_client_test.dart`).

**Consequences.** Adds one direct dependency (`dio`, plus `dio_web_adapter`, `http_parser` and `mime` transitively). `package:http` is still in the lockfile as a transitive dependency of other packages, but the app code no longer imports it. Retry, logging or refresh-token handling can be added later as interceptors without touching the data sources.

---

## ADR-011: Build flavors (dev, staging, prod)

**Context.** Developers, QA and users need different backends and defaults, and testers must be able to install dev and prod builds side by side without mixing them up.

**Decision.** Three native flavors plus one env file per flavor:

| Layer | Where | What it sets |
|---|---|---|
| Android | `productFlavors` in `android/app/build.gradle.kts` | `applicationIdSuffix` (`.dev`, `.stg`), `versionNameSuffix`, launcher name via `resValue` → `@string/app_name` |
| iOS | Build configurations `Debug/Release/Profile-<flavor>` and shared schemes `dev`, `staging`, `prod` in `Runner.xcodeproj`; `ios/Podfile` maps each configuration | `PRODUCT_BUNDLE_IDENTIFIER` suffix, `FLAVOR_APP_NAME` → `CFBundleDisplayName` |
| Dart | `AppFlavor.parse(appFlavor)` in `AppConfig` | Which environment this is (the banner) |
| Values | `env/<flavor>.env` via `--dart-define-from-file` | URLs, simulator defaults, retention |

- **One `main.dart`.** No `main_dev.dart`. The flavor name comes from Flutter's own `appFlavor` constant, which `--flavor` sets. Values come from the env file. This leaves one entry point to maintain.
- **`default-flavor: dev`** in `pubspec.yaml`, so a bare `flutter run` keeps working on Android and iOS (once product flavors exist, both platforms require a flavor).
- **Unknown flavor → dev.** A misconfigured build shows the DEV ribbon rather than passing for production.
- **`env/dev.env` is committed** (no secrets, just offline defaults). `env/staging.env` and `env/prod.env` are git-ignored, with `.example` templates. CI compiles prod against `env/prod.env.example`.
- **Debugging:** `.vscode/launch.json` pairs each `--flavor` with its env file, for debug, profile and release.

**Consequences.** The flavor and env file are chosen separately, so `--flavor prod --dart-define-from-file=env/dev.env` is possible; the launch configurations and docs always pair them. The iOS project was edited by script on Windows and has not yet been built in Xcode; the first macOS build should confirm the schemes. Windows, Linux and web have no native flavors: run them with only the env file.

---

## ADR-012: Simulator roads: OSRM routes generated once, shipped as Dart constants

**Context.** The simulator drove in straight lines to random points, so vehicles cut across buildings, rivers and toll-road embankments. A road-following demo needs real street geometry, but the app must still run offline, show 500 vehicles and give the same route history every time.

**Decision.** `tool/generate_sim_roads.dart` picks 6 depots and ~50 delivery stops in Jakarta, snaps them to the nearest street, links each to its 4 nearest neighbours and asks the public OSRM demo server for the driving route along each link, in both directions. The result is written to `lib/simulator/data/jakarta_roads.dart` as encoded polylines plus a typical speed per segment, and committed. At runtime `RoadNetwork` decodes it once and finds trips between any two places with Dijkstra.

**Why not the alternatives?**
- *Call OSRM while the app runs:* the demo server is limited to one request per second, so 500 vehicles cannot use it, and the demo would need internet.
- *Ship a road graph and route on the device:* trips could go anywhere, but the data and code would be many times larger for little visible gain.
- *Load the data as a JSON asset:* needs `rootBundle`, which makes the simulator async and keeps it out of plain unit tests.

**Consequences.** No new package and no network at runtime; the data file is about 0.5 MB of source. Vehicles only drive between the generated places, and road speeds are OSRM's free-flow estimates (time of day is applied on top). Regenerating needs internet and about six minutes. The geometry comes from OpenStreetMap (ODbL), so the data file and the docs carry the attribution.

---

## ADR-013: Geofence events are detected on the client

**Context.** F5 needs an enter/exit event each time a vehicle crosses a zone edge, exactly once per crossing. There is no backend yet that could evaluate zones, and the simulator must demo the feature offline.

**Decision.** Zones and events are stored in Drift (schema v2). `DetectGeofenceTransitions`, a pure-Dart use case, runs on every live snapshot inside `GeofenceMonitor`. Leaving needs a sample 25 m past the edge (hysteresis); the first sample of a (vehicle, zone) pair only records its state.

**Why not the alternatives?**
- *Detect on the server:* the right home once a backend exists (it sees every sample even when no app is open), but there is none today. The use case has no Flutter imports, so it can move to a Dart server unchanged.
- *Dwell time instead of a distance buffer:* also stops edge flapping, but delays every event, including clean crossings.
- *Persist occupancy across restarts:* would turn a restart into "no event" only for vehicles that crossed while the app was closed, at the cost of another table. Silent first sight already avoids false events.

**Consequences.** Events are only detected while the app is open and signed in; crossings while it is closed are not logged. Zones live on one device. Both are fine for the admin MVP and are the first things a backend would take over.

---

## ADR-014: Daily report built on the client, exported as CSV through the share sheet

**Context.** F7 asks for distance, active time, stops and average speed per vehicle per day, with CSV export. The backend contract (see ARCHITECTURE) has no report endpoint, and the simulator must demo the feature offline. The export has to work on Android, iOS and the Windows desktop build used for local runs.

**Decision.** `BuildDailyReport` computes the report on the device from the existing route history, using the same trip detection (F6) as replay. The CSV is written to the temporary directory and handed to the system share sheet with `share_plus`. The CSV values do not follow the device language (English headers, ISO dates, `.` decimals).

**Why not the alternatives?**
- *A report endpoint on the server:* the right home for large fleets or long periods, but there is no backend yet. The use case is pure Dart, so it can move to a Dart server unchanged.
- *Save to a folder the user picks (`file_selector`):* works on desktop, but on Android and iOS sending the file is what admins do next anyway. The share sheet covers mail, chat, Drive and "Save to Files" with one package.
- *Localized CSV (`,` decimals in Indonesian):* matches an Indonesian-locale Excel, but a file that changes with the phone's language breaks spreadsheets built on earlier exports. Machine-readable values are the safer default.
- *Excel (`.xlsx`):* nicer formatting, but needs a heavy package; CSV opens in every spreadsheet.

**Consequences.** A report reads one route per vehicle, about 2,880 samples each on a 30 s interval, so 500 vehicles is roughly 1.4 M samples processed on the device. That is seconds, not minutes, but it is the first thing to move to a server. Linux has no file share target, so export shows an error there (there is no Linux release). Indonesian Excel users may need "Data → From Text" to read the decimals.

---

## ADR-015: Admin and driver roles in one app

**Context.** Driver mode first lived in Settings, open to any signed-in user. But admins and drivers do different jobs: an admin watches the whole fleet, a driver reports one vehicle. A driver should not browse every vehicle's history, and an admin's phone should never send its location as a truck.

**Decision.** One app, two roles. The login response carries `role` (`admin` or `driver`). The admin sign in stays the main page, with a **Sign in as driver** button. The driver sign in takes credentials, then the vehicle from a searchable list, which starts the shift. An account used on the wrong sign in is signed out again with a message pointing to the right one. `appGateProvider` maps the session and shift to what the router may show, so each role reaches only its own screens.

**Why not the alternatives?**
- *Two separate apps:* the cleanest split for a real product, but twice the build, store listing and release work for a portfolio app. Roles in one codebase can still become two entry points later.
- *Let the user pick the role on the sign in:* the client would decide what an account may do. The server must decide.
- *Vehicle on the same form as the credentials:* the vehicle list belongs to the fleet and needs a token, so it loads after step 1. In the demo it would load either way, but the real API would refuse it.

**Consequences.** The backend must return `role` (sessions without it read as admin, for sessions stored before roles existed; unknown values are errors). There is no per-driver vehicle assignment yet: any driver can pick any vehicle. A server-side assignment would only filter the list in step 2. A driver's sign out ends the shift, so a phone shared between drivers does not carry one driver's shift into the next.

---

## ADR-016: Driver routes from an OSRM server

**Context.** On shift, the driver needs the way to the next destination: a line on the map, the distance and the time. Real road routing needs a routing engine. The app has no backend of its own, and the demo must still work with none.

**Decision.** `PlanRoute` asks an OSRM server (`/route/v1/driving`) at `ROUTING_URL`. Dev uses the public demo server (`router.project-osrm.org`); staging and production are meant to self-host OSRM, or leave `ROUTING_URL` empty. Without a server, or when it fails, the route is a dashed straight line with a time estimated at 25 km/h, and the road route is tried again on the next plan. A route is planned again only when the next stop changes or the driver is 250 m from where it started, at most every 30 s.

**Why not the alternatives?**
- *Routing on the fleet backend:* the cleanest place (one key, server-side caching), but there is no backend yet. The `RoutingRepository` interface lets a backend endpoint replace OSRM without touching the domain or UI.
- *Google Directions / Mapbox:* better traffic data, but they need API keys and billing in a public portfolio repo, and their terms tie the route to their own map tiles.
- *Hand off to Google or Apple Maps:* turn-by-turn for free, but the driver leaves the app, and the fleet app no longer shows the plan next to the stop list.
- *The simulator's own road graph:* only covers the demo places, not where a real phone is.

**Consequences.** Each plan sends the start and end coordinates to the routing server, without a token or vehicle id. Pointing dev at the public demo server is acceptable for development but not for real drivers: its usage policy forbids heavy use, and it would learn their positions. Production must self-host or switch routing off (security table in ARCHITECTURE). Without traffic data, OSRM times are free-flow times and run short at rush hour.

---

## ADR-017: Admins assign stops through the endpoint drivers read

**Context.** Drivers received their stops from the fleet API or the simulator, but nobody in the app could set them: the roadmap left an admin screen open. The admin needs to plan a vehicle's day; the driver needs to receive exactly that plan.

**Decision.** A `dispatch` feature with one editor per vehicle and day, opened from the vehicle detail sheet. It saves with `PUT /vehicles/{id}/stops?date=…`, the same resource the driver reads with `GET`, through the same `StopsRemoteDataSource`. A save replaces the whole day in order; stops that keep their id are the same stop. Edits stay on the screen until **Save**. In the demo, the simulator keeps assigned rounds in memory in place of its generated round.

**Why not the alternatives?**
- *Add, move and delete endpoints per stop:* finer-grained, but a reorder becomes many calls that can half-fail, and the driver could fetch a half-edited round. One `PUT` per day is atomic and easy to make idempotent.
- *Push the new round to the driver's phone:* needs a push channel the app does not have. Drivers already refresh on shift start and with pull to refresh, which is enough for a round planned ahead.
- *A separate dispatch tab:* a fifth tab breaks the four-tab limit (Assumptions, 3), and planning always starts from a vehicle.

**Consequences.** The backend must accept the `PUT` and return the saved list with ids. A driver on shift sees a changed round only after their list refreshes. Past days are read-only by rule. Simulator assignments are lost when the app restarts or the simulator settings change.

---

## ADR-018: Track export as GPX and GeoJSON; share links made by the server

**Context.** Admins asked to take a route out of the app: into Google Earth or a GIS tool, or to someone without an account (a customer waiting for a delivery, an insurer after an incident).

**Decision.** Two features on the history screen. *Export* writes the route on screen as GPX 1.1 or GeoJSON and hands it to the share sheet, like the CSV report (ADR-014). *Share links* ask the fleet server (`POST /vehicles/{id}/share-links`) for a read-only link to one vehicle and range that expires after 1 hour, 24 hours or 7 days, and share the URL. Share links are offered only with a fleet server and the simulator off.

**Why not the alternatives?**
- *KML as well:* Google Earth and most GIS tools open GPX, and GeoJSON covers web maps and scripts. A third format adds tests, not reach.
- *Links built by the app (for example the track encoded in the URL, or a file on a public bucket):* the app cannot make a link stop working, and a route is location data. Only a server can enforce the expiry and revoke a link.
- *Any lifetime the admin types:* forgotten links should not live for months. Three fixed choices cover "now", "today" and "this week".
- *Fake links in the demo:* the simulator has no page to link to. A link that opens nothing is worse than no button.

**Consequences.** Exports are written on the device and never leave it except through the share sheet. Share links need the backend to host the page, enforce `expires_at`, and ideally let admins revoke a link; none of that is in this repository. In the demo, the share link option is hidden.

---

## Package register

Every dependency and why it is here. Remove a package together with its row.

| Package | Layer | Reason |
|---|---|---|
| `flutter_riverpod`, `riverpod_annotation` | all | ADR-001 |
| `go_router` | presentation | Declarative routing, redirect-based auth guard, tabs that keep state |
| `flutter_map`, `latlong2` | presentation | ADR-002 |
| `geolocator` | data | Permission states, current position, and driver mode's background position stream (Android foreground service, iOS background updates), wrapped in `GeolocatorLocationSource` |
| `web_socket_channel` | data | ADR-005 |
| `dio` | data | ADR-010. REST: login, vehicles, history. Wrapped in `ApiClient` |
| `drift`, `drift_flutter` | data | ADR-003. `drift_flutter` opens the DB on every platform |
| `flutter_secure_storage` | data | Session token in Keychain / Keystore (security requirement) |
| `freezed_annotation`, `json_annotation` | data | Immutable DTOs + JSON |
| `fpdart` | domain | ADR-006 (`Either`, `Unit`). A pure-Dart utility, allowed in the domain |
| `intl`, `flutter_localizations` | presentation | Localization and number/date formatting |
| `share_plus` | data | F7 CSV export, GPX/GeoJSON export and share links: the system share sheet (mail, chat, Drive, Save to Files; the Windows share dialog). Wrapped in `FileSharer` |
| `path_provider` | data | Temporary directory for the exported CSV. Already in the build through `drift_flutter`; listed because we now import it directly |
| dev: `build_runner`, `riverpod_generator`, `freezed`, `json_serializable`, `drift_dev` | — | Code generation |
| dev: `mocktail` | — | Mocks without codegen |
| dev: `integration_test`, `flutter_test`, `flutter_lints` | — | Testing and lints |

---

## Assumptions

Where the brief was unclear, these choices were made and the work continued:

1. **Flutter version.** The brief says ≥ 3.22. The code uses Dart 3.8+ features (null-aware collection elements, wildcard `_` parameters) and current package versions, so the real minimum is **Flutter 3.38 / Dart 3.10**.
2. **Scope.** All Priority 1 features (F1–F4) are built. From Priority 2, **F6 (trip/stop detection)** was built first, because the history summary uses it, then **F5 (geofence)**, including the geofence-form widget test from the test minimum, then **F7 (daily report)**, which builds on F6 (ADR-014).
3. **Navigation.** Four tabs (Map, History, Zones, Settings), the four-tab limit. The daily report (F7) opens full screen from a button on the History tab rather than adding a fifth tab.
4. **Admins and drivers.** The admin is the primary user of the MVP. Driver mode (sending GPS) was added afterwards (ADR-004), with its own role, sign in and screens in the same app (ADR-015). The login response is assumed to carry the role. The backend is assumed to accept `POST /vehicles/{id}/positions` idempotently per vehicle and time; with the simulator on, the phone takes over the chosen simulated vehicle instead.
5. **Vehicle status** is computed on the client with fixed thresholds (3 km/h, 5 min) in `AppConstants`.
6. **Simulated history** is generated on demand and is deterministic per vehicle and day. It is *not* a recording of what the live simulator showed earlier. It parks vehicles from 22:00 to 05:00 so a 24-hour replay looks like a working day. Vehicles follow real Jakarta roads (ADR-012).
7. **Languages.** UI in English and Bahasa Indonesia (follows the device). Docs are in English for a wider portfolio audience.
8. **`features/settings`** was added as a feature (not in the original folder list) because the Settings screen and simulator toggle need their own domain and data.
9. **`core/database` and `core/router`** were added under `core` (not in the original list) because the database and router are shared by every feature.
