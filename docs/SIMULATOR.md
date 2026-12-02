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
| Update rate | 1 batch per second | 1 sample per 30 s |
| Area | Central Jakarta (−6.30…−6.10, 106.70…106.95) | same |
| Movement | Straight line to a random waypoint at 20–60 km/h (±5 jitter) | same, plus parked 22:00–05:00 |
| Stops | 40% chance on arrival, 3–15 min | 70% chance, 15–60 min |
| Offline | ~once per 4 h per vehicle, for 2–10 min. 10% start offline | same |
| Battery | drains ~3%/h driving, recharges when parked below 15% | same |

**Initial mix:** 70% driving, 20% parked, 10% offline, so every status colour shows up the moment the map opens. Offline vehicles first appear at a stale position (6–30 min old) and turn grey.

**Deterministic:** the fleet is seeded (`seed: 42`), so names and plates are stable between runs. History is seeded per *vehicle + day*, so replaying the same vehicle and day always draws the same route.

## How it plugs in

`FleetSimulator` implements the same three interfaces as the real backend clients:

```
TrackingRemoteDataSource      ← WebSocketTrackingDataSource | FleetSimulator
VehicleRemoteDataSource       ← HttpVehicleRemoteDataSource | FleetSimulator
RouteHistoryRemoteDataSource  ← HttpRouteHistoryRemoteDataSource | FleetSimulator
```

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
flutter create --platforms=windows .   # one time; generates windows/
flutter run -d windows
```

## Regenerating the README screenshots

`integration_test/screenshots_test.dart` drives the real app (simulator + real OSM tiles) on a phone-sized viewport and writes PNGs:

```bash
flutter test integration_test/screenshots_test.dart -d windows \
  --dart-define=SCREENSHOT_DIR=$PWD/docs/screenshots
```

## Limitations

- No road network: vehicles cut across blocks in straight lines. Good enough to show tracking, replay and stops, but not realistic routing (an OSRM-based router is on the roadmap).
- Simulated history is generated, not recorded: replaying a vehicle does not show what the live simulator did earlier.
- Simulated vehicles do not trigger the device's own location.
