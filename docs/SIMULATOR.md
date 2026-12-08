# Vehicle Simulator

The simulator (feature F4) lets you demo and develop the app with no backend and no physical trackers. It runs inside the app.

## Turning it on

It is **on by default**. To change it:

- **In the app:** Settings → *Vehicle simulator* (on/off) and *Simulated vehicles* (10 / 50 / 200 / 500). Changes apply immediately and persist.
- **First-launch defaults:** per flavor in `env/<flavor>.env`. It is on in `dev` and off in the `staging`/`prod` templates.

  ```
  SIMULATOR_ENABLED=true
  SIMULATOR_VEHICLE_COUNT=50
  ```

  then `flutter run --flavor dev --dart-define-from-file=env/dev.env` (or the **dev** entry in VS Code's Run & Debug).

With the simulator off and no `WS_URL` set, the map explains that no live source is configured and offers a *Turn on simulator* button.

## What it does

| | Live map | Route history |
|---|---|---|
| Source | `FleetSimulator.watchPositions()` | `FleetSimulator.fetchRoute()` |
| Update rate | 1 batch per second | 1 fix per 30 s, plus one at each corner (≥30° turn) and when setting off or parking |
| Roads | Real Jakarta streets between 6 depots and ~50 delivery stops (see [Road data](#road-data)) | same |
| Trips | Hop to one of the 8 nearest stops (15%: back to the home depot) | Leave the home depot 06:00–08:00 for rounds of 4–8 clustered stops, visited nearest-first. Another round if back before 14:00. Parked at the depot overnight |
| Stops | 2–10 min at a stop, 5–20 min at a depot | 8–30 min at a stop, 30–60 min reloading at the depot |
| Offline | Tracker silent ~once per 4 h of driving, for 2–10 min; the vehicle keeps moving. 10% start offline | same |
| Battery | drains ~3%/h driving, recharges when parked below 15% | same |

**How vehicles drive:**

- **Speed** follows each street's typical free-flow speed from OSRM (toll roads ~80 km/h, side streets ~25), times a per-driver factor (0.85–1.05).
- **Traffic** by time of day: rush hours (07:00–09:30, 16:00–19:30 on weekdays) cut speed to ~40–45% of free flow, midday ~70%, night ~95%. Each vehicle also drifts between local jams and clear stretches.
- **Acceleration and braking:** speed changes at most ~1.2 m/s² up and ~2.5 m/s² down. Drivers look 150 m ahead and slow for corners (35 km/h for a bend, 20 for a junction turn, 12 for a U-turn) and to a stop at their destination.
- **Red lights:** ~0.8 per km of city street (not toll roads), 15–90 s at 0 km/h. These are shorter than the 3-minute minimum stop, so route history keeps them inside the trip.
- **GPS error:** reported positions carry ~3 m of error that drifts slowly (a parked vehicle wanders a few metres), and reported speed wobbles ±0.7 km/h while moving.

**Initial mix:** 70% driving, 20% parked, 10% offline, so every status colour shows up the moment the map opens. Offline vehicles first appear at a stale position (6–30 min old) and turn grey.

**Deterministic:** the fleet is seeded (`seed: 42`), so names and plates are stable between runs. History is simulated per *vehicle + day* from midnight, so replaying the same vehicle and day always draws the same route, and any time range is an exact slice of that day.

## How it plugs in

`FleetSimulator` implements the same five interfaces as the real backend clients:

```
TrackingRemoteDataSource      ← WebSocketTrackingDataSource | FleetSimulator
VehicleRemoteDataSource       ← VehicleRemoteDataSourceImpl | FleetSimulator
RouteHistoryRemoteDataSource  ← RouteHistoryRemoteDataSourceImpl | FleetSimulator
PositionUploadRemoteDataSource ← PositionUploadRemoteDataSourceImpl | FleetSimulator
StopsRemoteDataSource         ← StopsRemoteDataSourceImpl | FleetSimulator
```

**Driver mode takeover.** When a phone in driver mode uploads positions for a vehicle, the simulator stops moving that vehicle. The live map shows its last uploaded sample, and route history shows the simulated track until the first upload, then the uploaded samples.

**Driver stops.** `fetchStops` gives each vehicle a delivery round for the day: 5–8 stops clustered around one area, visited nearest-first from its home depot, then back to the depot. Like history, it is seeded by vehicle and day, so the same driver sees the same round all day. A round an admin saves with **Assign stops** (`saveStops`) replaces the generated one for that vehicle and day. It is kept in memory, so it lasts until the app restarts or the simulator settings change.

The choice is made only in the DI files (`*_providers.dart`) through `fleetSimulatorProvider`, which returns `null` when the toggle is off. Code in `lib/features/` never imports `lib/simulator/`, except the DI files.

## Stress test: 500 vehicles

Settings → *Simulated vehicles* → **500**. The F1 target is smooth panning and zooming with 500 markers. To profile:

```bash
flutter run --profile
```

Open DevTools → Performance and pan the map. Only `VehicleMarkersLayer` should rebuild on each tick. An automated widget test (`test/features/tracking/live_map_page_test.dart`) renders 500 markers.

## Running without a phone

Any Flutter target works. To run on Windows desktop (needs Visual Studio with C++):

```bash
flutter run -d windows --dart-define-from-file=env/dev.env
```

Windows has no native flavor, so pass only the env file (ADR-011).

## Regenerating the README screenshots

`integration_test/screenshots_test.dart` drives the real app (simulator + real OSM tiles) on a phone-sized viewport and writes PNGs:

```bash
flutter test integration_test/screenshots_test.dart -d windows \
  --dart-define=SCREENSHOT_DIR=$PWD/docs/screenshots
```

## Road data

The streets come from [OpenStreetMap](https://www.openstreetmap.org/copyright) (© OpenStreetMap contributors, ODbL), routed with [OSRM](https://project-osrm.org/). They are generated once and committed as Dart constants in `lib/simulator/data/jakarta_roads.dart`, so the app needs no network and no asset loading at runtime (ADR-012).

`tool/generate_sim_roads.dart`:

1. Snaps 6 depots (Pulogadung, Cakung, Sunter, Pluit, Kembangan, Pasar Minggu) and ~50 random points to the nearest street, skipping toll roads and points closer than 600 m to another place.
2. Links each place to its 4 nearest places, adding links until every place is reachable.
3. Asks OSRM for the driving route along each link in both directions, so one-way streets are respected.
4. Writes each route as an encoded polyline plus a smoothed typical speed per segment.

At runtime `RoadNetwork` decodes the file once and finds the fastest trip between any two places with Dijkstra.

To regenerate (needs internet; the public OSRM server allows one request per second, so it takes about six minutes):

```bash
dart run tool/generate_sim_roads.dart
```

## Limitations

- Vehicles only drive between the generated places, along the roads that link them. They never take a street that is not on one of those routes.
- Road speeds are OSRM's free-flow estimates; traffic is modelled by time of day, not from live data.
- Simulated history is generated, not recorded: replaying a vehicle does not show what the live simulator did earlier.
- Simulated vehicles do not trigger the device's own location.
