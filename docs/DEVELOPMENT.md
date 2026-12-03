# SummitGMTAltimeter Development Notes

Project state, design decisions, commands and pitfalls for contributors. For installation and usage see the root [README](../README.md).

## Project

Garmin Connect IQ watch face (app type: watch face) for the Fēnix 7, 8 and 9 families: an aviation-style analog dial with a radial altitude scale, an optional secondary-city pointer, local clock hands, date, temperature, altitude, battery and pressure-trend indicators.

- Minimum API 5.2.0 (Fēnix 7); Fēnix 8/9 build at 6.0.3. 20 product IDs in `manifest.xml`.
- Permissions: `Positioning`, `SensorHistory`.
- Fēnix 6 support was tried and abandoned (API 3.4 lacks `getVectorFont` and `drawRadialText`, and has a 9-argument method limit).

| File | Role |
| --- | --- |
| `source/RingRenderer.mc` | All geometry and drawing, with per-display-size cached layout |
| `source/SummitGMTAltimeterView.mc` | Runtime coordination, sensor/weather reads |
| `source/AltitudeModel.mc` | Altitude ranges and hysteresis |
| `source/GMTModel.mc`, `source/TimeUtilities.mc` | City time conversion |
| `source/GmtCityMenu.mc`, `source/FaceSettingsMenu.mc`, `source/SummitSettings.mc` | On-watch menus and settings |
| `source/BarometricTrendModel.mc` | Pressure trend |
| `source/SimulatorScenario.mc` | Simulator-only altitude override (release builds return null) |
| `source/ModeTransitionTests.mc`, `source/RendererTests.mc` | 27 logic tests and 3 draw smoke tests |
| `resources/settings/` | Garmin Connect settings (city, units, pointer color) |

## Behavior summary

- Altitude scale ranges 0–10,000, 10,000–20,000, 20,000–30,000 ft (or 0–3,000, 3,000–6,000, 6,000–9,000 m). Switching is above 10,250/20,250 ft and below 9,750/19,750 ft.
- The secondary-city pointer is off by default; yellow before noon, red from noon. The city code is never drawn.
- Fēnix 8/9 only (`live_compass` annotation; Fēnix 7 builds exclude it via `excludeAnnotations` in the jungle files): dim compass letters, a green heading pointer and a green degrees readout (whole degrees 0–359, 0 = true north). The digital altitude uses the altitude pointer's gold, and the temperature reads like `63°F`.
- The pointer color theme (Flightline amber, Arctic cyan, Monochrome off-white) colors the GMT pointer and the hand outlines. It can be set on the watch or in Garmin Connect.
- The date and battery windows are the same size and mirror each other. Battery bar: green above 20%, yellow at 20% or less, red at 10% or less (conventional levels, not confirmed Garmin values).
- Settings are read at start and on `onSettingsChanged()`. Battery is refreshed at most every five minutes.
- Sleep: the second hand is hidden. On burn-in-protected (AMOLED) devices the sleep face is hands only, with the pivot cycling through four corners by `minute % 4`. `onPartialUpdate()` is not implemented.

## Data sources

- **Altitude:** `Activity.getActivityInfo().altitude`. If null, the newest `SensorHistory.getElevationHistory` sample is used only when it is no more than 30 minutes old. Otherwise nothing is shown.
- **Compass heading:** `Activity.Info.currentHeading`, then `Position.getInfo().heading` (radians, true north), normalized to [0, 360). Null means no pointer is drawn.
- **Temperature:** nullable cached weather conditions, converted after a null check.
- **Pressure trend:** `SensorHistory` samples spanning at least two hours, in hPa per three hours.
- **Sensor.getInfo():** not used. The `Sensor` permission is invalid for a watch face unless `Background` is also declared, and the SDK does not list Watch Face as a Sensor context.

Simulator success does not establish hardware behavior.

## Build and test

SDK: Connect IQ 9.3.0. A developer key is needed (`developer_key`, git-ignored; never commit it). Build targets one at a time because builds share `bin\gen`.

```powershell
# Development build
monkeyc.bat -d fenix7pronowifi -f monkey.jungle -o bin\fenix7pronowifi-check.prg -y .\developer_key -w

# Test build and run (tests run on fenix7pronowifi only; start connectiq.bat first)
monkeyc.bat -d fenix7pronowifi -f monkey.jungle -o bin\test_fenix7pronowifi.prg -y .\developer_key -w -t
monkeydo.bat bin\test_fenix7pronowifi.prg fenix7pronowifi /t

# Store package
monkeyc.bat -f monkey.jungle -o bin\SummitGMTAltimeter.iq -y .\developer_key -e -r -O 3p -w

# Slim release PRG for sideloading (about 28 KB)
monkeyc.bat -d fenix7pronowifi -f monkey.profile-clean.jungle -o bin\SummitGMTAltimeter-fenix7pronowifi.prg -y .\developer_key -r -O 3p -w
```

Expected: 30 tests pass. The draw tests are smoke tests only because `getPixel` is unavailable at API 5.2. When a build step follows a failed one, delete old `.prg` files first. Copying a PRG to the watch over MTP does not overwrite, so delete the old file first.

## Validation status

- Builds are clean for `fenix7pronowifi`, `fenix847mm` and `fenix9pro51mm`; 30/30 tests pass on Fēnix 7 Pro in the simulator.
- Simulator-checked sizes: 240, 260, 280, 416, 454 and 466 px.
- A Fēnix 7 Pro release PRG (including the on-watch Pointer color menu and the altitude read path) has been run on a physical watch and works.
- Not hardware-tested: Fēnix 8/9, compass, burn-in, sleep/wake and battery impact. The elevation-history fallback has not been specifically exercised (it only runs when activity altitude is null).

## Prebuilt PRGs

`prebuilt/` holds one release PRG per manifest product (`SummitGMTAltimeter-<product>.prg`, about 617 KB total), tracked via the `!/prebuilt/*.prg` exception in `.gitignore`. Rebuild them whenever source changes that affects behavior, with one build per product ID in `manifest.xml`:

```powershell
monkeyc.bat -d <product> -f monkey.jungle -o prebuilt\SummitGMTAltimeter-<product>.prg -y .\developer_key -r -O 3p -w
```

Delete the extra files the compiler writes next to each PRG (`*-settings.json`, `*.prg.debug.xml`, `gen`, `external-mir`, `internal-mir`) so only the `.prg` files remain, and update the README table if products change.

## Possible follow-up

- Reduce polygon allocation and share fonts between caches.
- Skip sensor refreshes during protected sleep.
- Hardware validation of burn-in, compass, low power and battery impact; no battery-life claim is supported without measurement.
- Store publishing.

## Compiler and SDK pitfalls

- A nullable union type is written `A or B or Null`. Initialize nullable locals with a typed null cast, for example `null as Foo?`.
- Override return types must match the full base signature.
- `Toybox.Lang` imports are file-local.
- `SensorHistory` numeric `:period` is a sample count; use a `Time.Duration` for elapsed time.
- Full `-e` package builds validate every compatible product; match launcher icon sizes to avoid warnings.
- Older APIs limit method arguments (9 on API 3.x).
- `Dc.getPixel` and `BufferedBitmap.getPixel` are unavailable at API 5.2.
