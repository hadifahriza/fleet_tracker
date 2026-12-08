# Architecture

Fleet Tracker uses Clean Architecture, split by feature first and by layer second. This document covers the layers, the dependency rule, how a GPS sample travels to a marker on screen, and the algorithms behind replay and trip detection.

## Layers

| Layer | Contains | May import | Must not import |
|---|---|---|---|
| **Domain** | Entities, repository interfaces, use cases | Dart SDK, `fpdart`, `core/error/failures.dart`, `core/utils/*`, `core/constants/*`, other features' **domain** | Flutter, Riverpod, `dio`, Drift, geolocator, map packages, any `data/` or `presentation/` |
| **Data** | DTOs (`freezed`), data sources (REST, WebSocket, Drift, geolocator), repository implementations | Domain, `core/*`, any package | `presentation/` |
| **Presentation** | Pages, widgets, Riverpod controllers | Domain (use cases and entities), `core/*`, Flutter | Data sources directly |

**The dependency rule is enforced, not just documented.** `test/architecture/dependency_rule_test.dart` scans every file under `lib/features/*/domain/` and fails if it imports a forbidden package or another layer.

Each feature has exactly one wiring file, `lib/features/<feature>/<feature>_providers.dart`, where data sources, repositories and use cases are bound. Controllers only ever `ref.read(...UseCaseProvider)`.

```mermaid
flowchart TB
  subgraph feature["lib/features/&lt;feature&gt;"]
    direction TB
    subgraph presentation
      pages --> widgets
      pages --> controllers
    end
    subgraph domain
      usecases --> repoI["repository interfaces"]
      usecases --> entities
    end
    subgraph data
      repoImpl["repository impls"] --> datasources
      repoImpl --> models["models (DTO)"]
    end
    di["&lt;feature&gt;_providers.dart"]
  end
  controllers --> usecases
  repoImpl -.implements.-> repoI
  models -.toEntity().-> entities
  di -.binds.-> repoImpl
  di -.binds.-> usecases
```

## Startup

`main.dart` calls `bootstrap()` before `runApp`. It:

1. Opens the Drift database.
2. Loads persisted settings (`GetSettings`), falling back to defaults on any error.
3. Restores the session (`GetCurrentSession`), clearing it if expired.
4. Runs `ApplyRetentionPolicy`, which deletes cached location samples older than `LOCATION_RETENTION_DAYS`.

The results are passed as provider overrides. Because of this, the router knows on the very first frame whether to show login or the map, and the theme never flashes.

## Data flow: from GPS to marker

```mermaid
sequenceDiagram
  autonumber
  participant Src as Source<br/>(WebSocket or FleetSimulator)
  participant DS as TrackingRemoteDataSource
  participant Repo as TrackingRepositoryImpl
  participant UC as WatchLiveFleet (use case)
  participant P as liveFleetProvider
  participant L as VehicleMarkersLayer

  Src->>DS: batch of samples (JSON / simulated)
  DS->>Repo: List<VehiclePositionModel>
  Repo->>UC: Right(List<VehiclePosition>) or Left(Failure)
  Note over UC: keep latest sample per vehicle<br/>(ignore out-of-order)<br/>join with registry<br/>ResolveVehicleStatus(now)
  UC->>P: Right(List<LiveVehicle>)
  P->>L: AsyncData(fleet)
  Note over L: only the marker layer rebuilds.<br/>Tiles and camera are untouched.
```

- **Batching.** Sources emit one list per tick, not one event per vehicle, so the map redraws once per tick even with 500 vehicles.
- **Status is derived, never sent.** `ResolveVehicleStatus` sets *offline* when the last sample is older than 5 min, *moving* when speed ≥ 3 km/h, and *idle* otherwise. Every client applies the same rule.
- **Source selection** happens only in the DI files: simulator if enabled → WebSocket if `WS_URL` is set → `NotConfiguredDataSource`. The last one fails with `RealtimeNotConfiguredFailure`, which the UI turns into a "Turn on simulator" action.

### Wire protocol (real backend)

| Endpoint | Shape |
|---|---|
| `POST /auth/login` | `{email, password}` → `{token, user_id, email, display_name, expires_at, role}`, where `role` is `admin` or `driver` |
| `GET /vehicles` | `[{id, name, plate_number}]` |
| `GET /vehicles/{id}/positions?from=ISO&to=ISO` | `[VehiclePosition]` |
| `POST /vehicles/{id}/positions` (driver mode) | `{"positions":[VehiclePosition, …]}`, times in UTC. Must be idempotent per vehicle and `recorded_at`, because a batch whose response was lost is sent again |
| `GET /vehicles/{id}/stops?date=YYYY-MM-DD` (driver mode) | `[{id, name, lat, lng}]`: the vehicle's assigned stops for the day, in visiting order |
| `PUT /vehicles/{id}/stops?date=YYYY-MM-DD` (admin) | Body `[{id?, name, lat, lng}]` in visiting order; replaces the day and returns the saved list with ids. Stops sent with their id are the same stop (a driver keeps its arrival); stops without one are new |
| `ROUTING_URL/route/v1/driving/{lng},{lat};{lng},{lat}` | OSRM, not the fleet backend: `?overview=full&geometries=geojson`, no auth header |
| `POST /vehicles/{id}/share-links` (admin) | Body `{"from": ISO, "to": ISO, "expires_in_seconds": n}` → `{"url": "https://…", "expires_at": ISO}`. The server hosts the read-only page and must stop serving it after `expires_at` |
| `WS_URL?token=…` | text frames `{"positions":[VehiclePosition, …]}` |

`VehiclePosition` = `{vehicle_id, lat, lng, heading_deg, speed_kmh, battery_percent?, recorded_at}`. Malformed WebSocket frames are skipped rather than killing the stream. A dropped socket is reconnected with backoff (ADR-005); to reject a token, close with code 1008, 4001 or 4401 so the client signs out instead of retrying.

## Error handling

```
data source throws            repository (guard())            UI
───────────────────────       ─────────────────────           ──────────────────────────
NetworkException         →    NetworkFailure            →     "Can't reach the server…" + Try again
UnauthorizedException    →    SessionExpiredFailure     →     signs out, back to login
ServerException(code)    →    ServerFailure(code)       →     "The server had a problem…"
CacheException           →    CacheFailure              →     "Couldn't read data stored…"
(not configured)         →    RealtimeNotConfigured     →     + Turn on simulator
anything else            →    UnexpectedFailure         →     generic message (never a stack trace)
```

For REST calls, `ApiClient` (Dio) turns a `DioException` into the exceptions above before a data source sees it: 401 → `UnauthorizedException`, other bad statuses → `ServerException(code)`, timeouts and connection errors → `NetworkException`. One `AuthInterceptor` adds the bearer token to every request except login.

`Failure` is a `sealed class`, and `failure_message.dart` maps it with an exhaustive `switch`. Adding a new failure type is a compile error until the UI handles it. Riverpod's automatic retry is turned off (`ProviderScope(retry: …)`), so every error shows an explicit **Try again**.

## Route history and replay (F3)

1. `GetRouteHistory` validates the range (end after start, at most 7 days) **before any I/O**.
2. `RouteHistoryRepositoryImpl` is network-first with cache fallback: fetch, write to Drift (best effort), return. When offline it serves the cached samples.
3. `DetectTripsAndStops` summarises the track.
4. `ReplayController` is a ~30 fps playback clock driven by a `Stopwatch`, so playback speed stays correct even when frames drop.
5. `InterpolateReplayFrame` uses a binary search (O(log n)) to find the two samples around the replay time and interpolates position, speed and heading (heading takes the shortest arc, so 350° → 10° passes through 0°).

**Why it stays smooth for 24 h:** the polyline layer watches only the route, and the replay marker layer watches only the replay clock. A 2,880-point polyline is built once, while each frame rebuilds a single marker.

### Export and share links

`TrackShareMenu` (next to the daily report button), `ExportTrack` and `CreateShareLink` (domain), `TrackFormats` (data), ADR-018.

- **GPX / GeoJSON** export exactly the route on screen: same vehicle, range and points. GPX 1.1 is one `<trk>` with one `<trkseg>` (lat, lon, UTC time per point; GPX 1.1 has no speed or heading). GeoJSON (RFC 7946) is a FeatureCollection with one LineString in `[lng, lat]` order (a Point for a single sample); per-point times, speeds and headings are in `properties.coordinateProperties`, the convention mapping tools read. Coordinates are rounded to 6 decimals. JSON files are written without a BOM. An empty route cannot be exported.
- **Share links** are made by the fleet server, which hosts the page they open; the app only asks for one and shares the URL. The lifetime is one of 1 hour, 24 hours or 7 days. The app refuses an answer whose URL is not http(s) or that has no expiry. Share links are offered only with `API_BASE_URL` set and the simulator off: the simulator has no page to link to, and a server link would show different data from the simulated history on screen.

## Trip and stop detection (F6)

`lib/features/routes_history/domain/usecases/detect_trips_and_stops.dart`

| Parameter | Default | Reason |
|---|---|---|
| Stationary speed | 3 km/h | GPS jitter on a parked vehicle reads 0–2 km/h |
| Minimum stop | 3 min | Shorter halts are traffic, not stops |
| Maximum gap | 10 min | Longer silence means the tracker was off, so we don't guess |

Algorithm:

1. **Segment** the time-sorted samples wherever the gap between two samples exceeds 10 min.
2. **Classify** samples into runs of moving and stationary. A stationary run lasts until the next moving sample. Runs shorter than 3 min become moving.
3. **Merge** consecutive moving runs into a `Trip` (distance by haversine, max speed). Each remaining stationary run becomes a `Stop`.

Speed is used instead of displacement because it comes straight from the GPS chip and is much less noisy than the distance between two jittery fixes.

**Results on the sample data** (`test/features/routes_history/detect_trips_and_stops_test.dart`, 30 s sampling):

| Input track | Trips | Stops | Notes |
|---|---|---|---|
| Drive 10 min @ 36 km/h, park 5 min, drive 10 min | 2 | 1 | each trip ≈ 6 km; stop lasts exactly 5 min |
| Drive 5 min, **1 min pause**, drive 5 min | 1 | 0 | the pause is a traffic light, not a stop |
| Park 10 min, drive 10 min, idle 10 min @ 1 km/h | 1 | 2 | 1 km/h counts as stationary |
| Drive 10 min, **20 min gap**, drive 10 min | 2 | 0 | the gap splits the trip but is not called a stop |
| Empty or single sample | 0 | 0 | |

## Geofencing (F5)

`lib/features/geofence/domain/usecases/detect_geofence_transitions.dart`

A zone is a `CircleGeofence` (centre + radius) or a `PolygonGeofence` (3+ points, edges may not cross). Containment is computed in a flat projection around the tested point, which is accurate far below GPS error at city scale.

Each (vehicle, zone) pair is a two-state machine. An event fires only when the state flips:

| Rule | Why |
|---|---|
| Enter when a sample is strictly inside | The zone edge is what the admin drew |
| Exit only when a sample is more than **25 m** outside | GPS wanders 5–15 m; without a buffer a vehicle parked on the edge fires enter/exit pairs all day |
| First sample of a pair sets the state silently | A vehicle already in the depot at start-up, or when a zone is drawn around it, did not "enter" |
| Samples not newer than the last one for that vehicle are skipped | Duplicates and late WebSocket deliveries cannot fire twice |

```mermaid
flowchart LR
  WS[liveFleetProvider<br/>snapshot per batch] --> M[GeofenceMonitor]
  Z[(geofences table)] -->|watch| M
  M -->|DetectGeofenceTransitions| E{events?}
  E -->|yes| DB[(geofence_events)]
  E -->|yes| S[Snackbar on the map]
  DB --> T[Zones → Today]
```

`GeofenceMonitor` listens to the same stream as the live map, so there is no second connection; it runs while the map tab is alive, which is the whole signed-in session. Occupancy is kept in memory, so after a restart each vehicle's first sample re-establishes its state without an event. Events are keyed by (zone, vehicle, time), so saving the same event twice is a no-op, and deleting a zone deletes its events in the same transaction.

## Daily report (F7)

`lib/features/reports/domain/usecases/build_daily_report.dart`

The report has no storage or data source of its own. `BuildDailyReport` reads the vehicle list and each vehicle's route for the day from the existing repositories, then runs every track through `DetectTripsAndStops` (F6). The report and the replay summary therefore always agree, and the simulator, the REST backend and the offline cache all work without extra code.

```mermaid
flowchart LR
  V[VehicleRepository] --> B[BuildDailyReport]
  R[RouteHistoryRepository<br/>network first, cache fallback] -->|6 vehicles at a time| B
  B -->|per vehicle| D[DetectTripsAndStops]
  D --> Rep[DailyReport]
  Rep --> P[Report screen]
  Rep --> C[DailyReportCsv] --> S[share sheet]
```

| Rule | Why |
|---|---|
| Today is reported from midnight up to now; a future day is rejected before any I/O | Same up-front validation as replay |
| Routes are fetched 6 vehicles at a time | 500 vehicles load in seconds without sending 500 requests at once |
| One vehicle that fails to load fails the whole report | A row of zeros would look like a vehicle that did not drive; an explicit **Try again** is more honest |
| Average speed = distance ÷ active (trip) time | A truck that drove 1 h at 60 km/h should not show 2.5 km/h for the day. The fleet average weighs vehicles by their active time |
| No samples = "no data", not "parked" | A silent tracker and a parked vehicle mean different things to an admin |

**CSV export** (ADR-014). `DailyReportCsv` writes RFC 4180 with locale-independent values: English headers, ISO dates, `.` decimals, whole minutes, and an empty average speed for vehicles that never moved. Names that a spreadsheet would run as a formula (`=`, `+`, `-`, `@`) get a leading `'`. `FileSharer` (`lib/core/sharing/`) writes the file with a UTF-8 BOM (for Excel) to the temporary directory and opens the share sheet. Closing the sheet is not an error; any write or share error becomes `ExportFailure`.

Example (`fleet-report-2026-03-02.csv`):

```
date,vehicle_id,vehicle_name,plate_number,distance_km,active_minutes,trips,stops,stopped_minutes,avg_speed_kmh,gps_samples
2026-03-02,V001,Truk 001,B 1234 ABC,61.23,90,1,1,45,40.8,240
2026-03-02,V002,Van 002,B 5678 DEF,0.00,0,0,0,0,,0
```

## Admins and drivers

`lib/core/router/app_gate.dart`, `lib/features/auth/`, `lib/features/driver/presentation/pages/` (ADR-015)

Every session has a role from the server: `admin` or `driver`. Each role has its own sign in and its own app, and the router keeps them apart.

```mermaid
flowchart LR
  S((signed out)) -->|admin sign in| A[Admin app<br/>Map · History · Zones · Settings]
  S -->|Sign in as driver| D1[Driver sign in<br/>step 1: credentials]
  D1 --> D2[step 2: searchable vehicle list]
  D2 -->|Start shift| DR[Drive screen<br/>+ driver settings]
  DR -->|End shift| D2
  D2 -->|Sign out| S
  DR -->|Sign out ends the shift| S
  A -->|Sign out| S
```

- **The role comes from the server**, not from the page. `SignIn` is told which sign in it runs on; an account of the other role is signed out again and gets `WrongAccountTypeFailure`, whose message points to the right sign in. An unknown role is an error rather than a guess, and a session stored before roles existed reads as an admin.
- **`appGateProvider`** turns the session (and, for drivers, the shift) into one of `signedOut`, `admin`, `driverRestoring`, `driverChoosingVehicle` or `driverOnShift`. The router redirects on it through the pure `redirectFor`, which `app_gate_test.dart` checks route by route.
- **The vehicle list loads only after the driver's credentials are accepted**, because it belongs to the fleet and the API serves it to signed-in users. Hence two steps on one page. Ending a shift returns to step 2, so a driver can switch vehicles without signing in again.
- **Admins** never start driver mode: the gate watches `driverModeProvider` only for a driver. **Drivers** see the drive screen and a reduced Settings (theme, location permission, account): no simulator, history retention or fleet screens.

| | Admin | Driver |
|---|---|---|
| Live map, vehicle detail, route history, daily report, zones | ✓ | — |
| Simulator settings, history retention | ✓ | — |
| Start and end a shift, send location | — | ✓ |
| Theme, location permission, sign out | ✓ | ✓ (sign out also ends the shift) |

## Driver mode

`lib/features/driver/`

Driver mode turns a phone into a vehicle's tracker. The driver signs in, picks a vehicle and starts a shift; until they end it, the phone records its GPS and uploads it as that vehicle's positions.

```mermaid
flowchart LR
  G[geolocator stream<br/>foreground service / background] --> T[ThinDeviceFixes]
  T -->|kept| Q[(Drift queue<br/>queued_positions)]
  Q -->|every 15 s, 100 at a time| F[FlushPositionQueue]
  F --> U[PositionUploadRepository]
  U --> API[POST /vehicles/id/positions]
  U --> Sim[FleetSimulator<br/>takes over the vehicle]
```

**Lifecycle.** `DriverMode` (a Riverpod notifier) is watched by `appGateProvider` only while a driver is signed in, so it runs exactly then, whichever screen is open. At startup it restores the saved shift (stored in `setting_entries`) and the queue size, resumes GPS if a shift is running, and starts a 15 s upload timer. A driver's sign out ends the shift and sends what is left first. If the session expires instead, GPS and uploads stop, and the saved shift and queue resume at the next driver sign in. Ending a shift stops GPS and sends what is left right away; anything still queued keeps uploading while the driver stays signed in.

**Recording.** Fixes are handled one at a time, in arrival order, so a slow database write cannot reorder samples. `ThinDeviceFixes` keeps a fix only when:

| Rule | Why |
|---|---|
| Accuracy is 50 m or better | A cell-tower fix would make the vehicle jump around the map |
| At least 5 s since the last kept fix | Caps the rate when the platform delivers every second |
| Then: 30 s since the last kept fix (heartbeat), **or** moved 25 m, **or** turned 30° while moving at 3 km/h or more | A parked vehicle still shows as online; a moving one keeps its corners, like the simulator's history |

Fixes recorded before the shift started are skipped. Unknown speed becomes 0 and unknown heading keeps the last one. The queue is capped at a week of heartbeats (`driverQueueLimit`); beyond that the oldest samples are dropped.

**Uploading.** `FlushPositionQueue` sends the queue oldest first, 100 at a time, grouped by vehicle, and removes samples only after the server accepts them.

| Result | What happens |
|---|---|
| Accepted | Removed from the queue; "Last sent" updates |
| 4xx other than 408 and 429 | The batch is dropped, since sending it again would fail the same way |
| Network error, 5xx, 408, 429, session expired | The samples stay; the next attempt waits `UploadBackoff` (5 s doubling to 5 min, ±20% jitter). **Send now** skips the wait |

**Platform.** `GeolocatorLocationSource.positionStream` starts an Android foreground service with a persistent notification and asks iOS for background updates with the blue status-bar indicator (ADR-004). Background access is requested only when a shift starts, after its own explanation; if the driver refuses, the shift still runs while the app is open, and Settings says so. Windows and other desktops have no background mode.

**Simulator.** `FleetSimulator` also implements `PositionUploadRemoteDataSource`. Once a vehicle receives uploads, the simulator stops moving it: the live map shows the last uploaded sample, and route history shows the simulated track until the takeover, then the uploaded one. Driver mode can therefore be demonstrated without a backend. With neither the simulator nor an API configured, uploads fail with `RealtimeNotConfiguredFailure` and the samples stay queued.

### Destinations and route

`DriverItinerary` (controller), `ItineraryRules` and `PlanRoute` (domain), `itinerary_stops` (Drift, schema v4), ADR-016.

```mermaid
flowchart LR
  S[GET /vehicles/id/stops<br/>or simulator round] -->|refresh| T[(itinerary_stops)]
  O[Add stop<br/>on a map] --> T
  T --> C[DriverItinerary]
  P[DriverMode position] --> C
  C -->|within 75 m| A[mark arrived]
  C -->|next stop| R[PlanRoute] --> OSRM[OSRM server]
  R -.->|off or unreachable| L[straight line + estimate]
```

| Rule | Why |
|---|---|
| The list is stored on the phone; refreshing replaces only the assigned stops and keeps their arrival times | The list works offline, and a refresh never undoes the driver's progress or deletes their own stops |
| Assigned stops first in server order, then own stops in the order added | The fleet plans the round; the driver's additions do not reorder it |
| Next = the first stop not reached | One obvious target; Arrived also skips a stop |
| Arrival = any open stop within 75 m of a recorded fix (the closest) | Wider than accepted GPS error (50 m) plus a car park; out-of-order visits still count |
| Plan again when the next stop changes, or the driver is 250 m from where the route started, at most every 30 s | Follows detours without asking the server on every fix |
| No routing server, or it fails: a dashed straight line, time at 25 km/h, retried on the next plan | The driver always gets a direction and a distance |
| Ending the shift clears the list | Destinations belong to one shift |

### Stop assignment (admin)

`lib/features/dispatch/`: `StopAssignment` (controller), `GetAssignedStops` and `SaveAssignedStops` (domain), ADR-017.

The admin opens **Assign stops** from a vehicle's detail sheet. The editor works on one vehicle and one day: the round loads, the admin adds stops on a map, drags them into visiting order and removes them, and nothing is sent until **Save**. It reads and writes through the same `StopsRemoteDataSource` the driver app reads, so the saved list is exactly what the driver receives on their next refresh.

| Rule | Why |
|---|---|
| Today or a later day only | A past day can no longer be driven, and history should show what was really planned |
| Every stop has a name; at most 50 per day | The driver never sees an unnamed pin; 50 is a sanity limit for one vehicle |
| Saving replaces the whole day; existing stops keep their id | Order is part of the plan, and a driver already on the round keeps the ticks for stops that stay |
| An empty round can be saved | That is how a day's stops are cleared |
| Unsaved edits are confirmed before leaving or changing day | Reordering a long round should not be lost to a stray tap |

## Performance notes (F1: 500 markers)

- Markers are a `GestureDetector` → `Container` → `Icon`, with no shadows or images.
- `flutter_map` culls markers outside the viewport.
- Status counts live in a separate provider (`fleetStatusCountsProvider`), so the summary bar doesn't depend on marker positions.
- `live_map_page_test.dart` renders 500 markers in a widget test. For an on-device check, set Simulated vehicles to 500 in Settings.

## Security and privacy

| Requirement | Where |
|---|---|
| Token never in SharedPreferences | `AuthLocalDataSource` → `flutter_secure_storage` |
| Location data only after login | router redirect guard, so tracking providers are only created behind it |
| Explanation before the permission prompt | `location_flow.dart` → `LocationRationaleDialog`, then the OS prompt |
| Background location only while on shift | `driver_flow.dart` explains background use, then asks, only when a driver starts a shift. Android shows a foreground-service notification, iOS the blue indicator. See ADR-004 |
| Driver locations sent only while a driver is signed in and on shift | `appGateProvider` runs `DriverMode` for drivers only; a driver's sign out ends the shift |
| Share links expire | The app offers only 1 h, 24 h or 7 days, and shares only http(s) links with an expiry from the server, which must stop serving them after it (ADR-018) |
| Each role sees only its own screens | The role comes from the server; `SignIn` refuses the other role's accounts and `redirectFor` keeps admins and drivers on their own routes |
| Routing sends as little as possible | Only the start and end coordinates of a route go to `ROUTING_URL`, without a token or vehicle id. Empty `ROUTING_URL` sends nothing (straight lines). Production should self-host OSRM (ADR-016) |
| Configurable retention | `LOCATION_RETENTION_DAYS` → `ApplyRetentionPolicy` at startup |

> Outside driver mode, this device's location is never sent anywhere; it only centres the map. In driver mode it is sent as the chosen vehicle's position, from the start of the shift until its end.
