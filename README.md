# SummitGMTAltimeter

SummitGMTAltimeter is an aviation-inspired Garmin Connect IQ watch face for the Fēnix 7, 8, and 9 families. It combines an analog local-time dial with an auto-ranging altitude scale, an optional secondary-city time pointer, and compact weather, battery, and pressure-trend indicators.

## Default display

The local clock hands and altitude scale are shown by default. The face background is pure black. The date appears in a compact black inset window with a recessed, shadowed gray bevel; temperature and altitude appear near six o'clock. Temperature, altitude, and city-code readouts use the same scaled 20-point font, and the date uses the radial-label font. Battery charge is shown without text in a recessed window at nine o'clock that mirrors the date window at the same size: a bar that shrinks from full width as charge falls, green above 20%, yellow at 20% or less, and red at 10% or less. The altitude scale has no outer rim circle, uses 16-point labels, and the clock face is scaled to 96% so the GMT/compass band between the clock face and altitude ring is wider. Readouts are drawn beneath the moving time hands. Temperature defaults to Fahrenheit and altitude to feet. The altitude ring auto-ranges across 0–10,000 ft, 10,000–20,000 ft, and 20,000–30,000 ft, with hysteresis around each boundary; its annular-sector pointer has a black radial reference line, an inner arc at the tick ends, and an outer arc inside the display rim.

The watch-face settings menu provides selections for Secondary GMT, Temperature units (Fahrenheit or Centigrade), and Altitude units (feet or meters). When meters are selected, the altitude ring auto-ranges across 0–3,000 m, 3,000–6,000 m, and 6,000–9,000 m, labeling each range in 300 m increments, with hysteresis at each boundary and a pointer clamped to 0–9,000 m. The configurable pointer color theme also sets the colored outline of the gradually tapered, white-interior hour and minute hands, which end in a sharp point. The minute hand reaches close to the minute ticks, while the hour hand reaches close to the inner extent of the hour numerals. Flightline uses amber, Arctic uses cyan, and Monochrome uses off-white. The red second hand has a short white tip. The clock track uses flat-ended minute bars, a split 12 o'clock index, and stronger five- and quarter-hour marks; the hour numerals use a bold sans-serif font. The secondary-city pointer is **Off** by default; choose a city to show its DST-aware time as a pointer. A green compass pointer is available on Fēnix 8/9 builds. The pressure arrow appears only when the watch has sufficient pressure-history samples; unavailable weather or sensor values are omitted rather than fabricated.

## Screenshots

Simulator renders of the current build, one per watch family.

**Fēnix 7 Pro** (260 px MIP). The secondary city is off by default, so there is no secondary-city pointer. The Fēnix 7 build has no live compass, so there is no compass pointer or compass letters either.

![Fēnix 7 Pro simulator screenshot](docs/images/fenix7.png)

**Fēnix 8 47mm** (454 px AMOLED), with the compass pointer enabled (heading 0°), the dim compass letters, and the degree readout. The secondary city is off by default, so there is no secondary-city pointer.

![Fēnix 8 47mm simulator screenshot with compass pointer](docs/images/fenix8.png)

**Fēnix 9 Pro 51mm** (466 px AMOLED), with the green compass pointer and the secondary city set to Tokyo (yellow AM pointer). The altitude is 18,100 ft, so the altitude ring has toggled up from the 0–10,000 ft scale to the 10,000–20,000 ft scale (switching happens above 10,250 ft and back below 9,750 ft) while the Tokyo pointer stays active.

![Fēnix 9 Pro 51mm simulator screenshot with compass and Tokyo secondary-city pointers](docs/images/fenix9.png)

## Reading the face

- **Time:** the white hands with a colored outline show local hours and minutes; the thin red hand shows seconds.
- **Altitude:** the outer ring is the altitude scale, and its pointer shows current altitude. The ring auto-ranges (0–10,000, 10,000–20,000 and 20,000–30,000 ft, or 0–9,000 m in 3,000 m steps). The digital altitude is shown below the temperature.
- **Date and battery:** the window at three o'clock shows the day of the month. The matching window at nine o'clock is the battery gauge: a full green bar means full charge, it shortens as charge drops, turns yellow at 20% or less, and turns red at 10% or less. It shows no text.
- **Secondary city (optional):** choose a city in the settings and a yellow (AM) or red (PM) triangle between the clock face and the altitude ring points to that city's time on the 12-hour dial. On Fēnix 8/9 a green triangle marks compass heading, with dim N/NE/E/SE/S/SW/W/NW letters in the same band and the heading in degrees below the 12.
- **Pressure trend:** a small arrow beside the temperature shows rising, steady or falling pressure once enough history is available.

To change settings, open the watch-face options in Garmin Connect or on the watch: Secondary GMT, Temperature units, Altitude units, and the pointer color theme.

### Simulator scenario

The test-enabled Fēnix 7 Pro simulator build can configure a Tokyo secondary city and a simulator-only 18,100 ft altitude override. Normal defaults remain city Off and live activity altitude. This exercises the 10,000–20,000 ft range; model tests also cover the 20,000–30,000 ft range and pointer limits.

To configure and load this visual scenario, run from the project root:

```powershell
monkeyc.bat -d fenix7pronowifi -f monkey.jungle -o bin\test_fenix7pronowifi.prg -y .\developer_key -t -w
monkeydo.bat bin\test_fenix7pronowifi.prg fenix7pronowifi /t ModeTransitionTests.configureTokyo18100SimulatorScenario
monkeyc.bat -d fenix7pronowifi -f monkey.jungle -o bin\fenix7pronowifi-check.prg -y .\developer_key -w
monkeydo.bat bin\fenix7pronowifi-check.prg fenix7pronowifi
```

To restore the normal simulator inputs, run `ModeTransitionTests.clearSimulatorScenario`.

## Targets

The manifest lists Fēnix 7, Fēnix 8, and Fēnix 9 product IDs. See [`manifest.xml`](./manifest.xml) for the exact list. The release packaging command builds all SDK-compatible products.

For the Fēnix 7 Pro family, choose the product that matches the watch size:

- `fenix7pro`: standard Fēnix 7 Pro
- `fenix7spro`: Fēnix 7S Pro
- `fenix7xpro`: Fēnix 7X Pro
- `fenix7pronowifi`: Fēnix 7 Pro Solar Edition (No Wi-Fi)
- `fenix7xpronowifi`: Fēnix 7X Pro Solar Edition (No Wi-Fi)

Fēnix 8/9 builds include compass code; Fēnix 7 builds exclude it at compile time. The app's minimum Connect IQ API level is 5.2.0.

## Dependencies

- Garmin Connect IQ SDK 9.3.0 (Monkey C compiler and simulator tools)
- A developer signing key for signed deployment builds
- Visual Studio Code with the Garmin Monkey C extension is optional but useful for editing and product management

There are no third-party package dependencies. Supply your own signing key as `developer_key` in the project root, or update the `-y` argument in the build commands. The key is excluded from Git; never commit or share it.

## Build

Run commands from the project root. For a development build of one target:

```powershell
monkeyc.bat -d fenix7pronowifi -f monkey.jungle -o bin\fenix7pronowifi-check.prg -y .\developer_key -w
```

Create the optimized signed deployment package:

```powershell
monkeyc.bat -f monkey.jungle -o bin\SummitGMTAltimeter.iq -y .\developer_key -e -r -O 3p -w
```

Create an optimized signed Fēnix 7 Pro Solar PRG:

```powershell
monkeyc.bat -d fenix7pronowifi -f monkey.profile-clean.jungle -o bin\SummitGMTAltimeter-fenix7pronowifi.prg -y .\developer_key -r -O 3p -w
```

The `-e` option packages all SDK-compatible products, `-r` removes debug information, and `-O 3p` favors performance. Build device targets sequentially because Monkey C builds share generated files under `bin\gen`.

## Outputs

- `bin\SummitGMTAltimeter.iq` — optimized signed package for uploading to the Connect IQ store. It is not copied to a watch.
- `bin\<device>_SummitGMTAltimeter.prg` — device-specific program image for simulator or direct sideloading to a watch.
- `bin\test_*.prg` — test-enabled images; these are not release packages.

## Install

### Load it on the watch (developer sideload)

1. Build the `.prg` for your exact watch model (see [Targets](#targets) and [Build](#build)). A `.prg` built for a different product may not run.
2. Connect the watch to the computer with its USB cable. It appears as a drive (or as a portable device in Windows Explorer).
3. Open the watch's storage and copy the `.prg` into the `GARMIN\Apps` folder. If a file with the same name is already there, delete or replace it first; some tools will not overwrite it.
4. Eject the watch safely and unplug it. The watch may restart or take a moment to register the new file.

### Select the watch face

The app is a watch face, so it will not appear in the apps list.

1. On the watch, press and hold the **UP** button (or touch and hold the current watch face) to open the watch face menu.
2. Choose the watch face option, scroll to **SummitGMTAltimeter**, and select it, then choose **Apply**.

Menu wording varies a little by model and firmware.

### Open the custom settings menus

You can change settings in either place:

- **On the watch:** open the same watch face menu (hold **UP** while the face is showing), select SummitGMTAltimeter, and choose its settings or customize option. This opens the face's own **Settings** menu with three items:
  - **Secondary GMT:** choose **Off** (default) or a city to show its time as a pointer.
  - **Temperature:** Fahrenheit or Centigrade.
  - **Altitude:** Feet or Meters.
- **In the Garmin Connect app on your phone:** open the device, go to **Watch Faces**, select SummitGMTAltimeter, and open **Settings**. This also includes the pointer color theme (Flightline amber, Arctic cyan or Monochrome), which is not in the on-watch menu.

Changes apply to the face immediately.

The `.iq` file is never copied to a watch. It is the signed package you upload to the Connect IQ store, which then delivers the right build to each user's watch through the Connect IQ or Garmin Connect app.

## Data and validation notes

Altitude uses nullable `Activity.getActivityInfo().altitude`; `Sensor.getInfo()` is not called because the installed SDK does not list watch faces as a supported Sensor context. Temperature is read from nullable cached weather conditions. Pressure trends use `SensorHistory` when enough samples are available.

The 2026-11-30 optimized release build succeeded for 27 SDK-compatible devices without warnings. Fēnix 7 Pro No Wi-Fi, Fēnix 8 47 mm, and Fēnix 9 Pro 47 mm target builds also succeeded. All 26 Fēnix 7 simulator tests passed on 2026-12-02 after the dial and battery-gauge changes, and the battery bar's green, yellow and red states were verified in the simulator with temporary test values. A signed Fēnix 7 Pro PRG was copied to a physical watch, and the user confirmed the updated face looks correct. The earlier 2026-12-01 run covered city selection and time conversion, imperial and metric altitude ranges, metric scale labels and pointer limits, display-unit selection, and pressure-rate calculations. Physical-device sleep/wake, burn-in, and battery-impact behavior remain untested.

## License

Copyright (c) 2026 mcordery. Licensed under the [PolyForm Noncommercial License 1.0.0](LICENSE). You may use, modify and share this project for noncommercial purposes. Commercial use requires the copyright holder's written permission.

