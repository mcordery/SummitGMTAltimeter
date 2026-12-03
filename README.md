# SummitGMTAltimeter

SummitGMTAltimeter is an aviation-inspired Garmin Connect IQ watch face for the Fēnix 7, 8, and 9 families. It combines an analog local-time dial with an auto-ranging altitude scale, an optional secondary-city time pointer, and compact weather, battery, and pressure-trend indicators.

> **Just want to use it?** You don't need to build anything. Ready-to-install files for every supported watch are in the [`prebuilt/`](./prebuilt) folder: pick the file for your model, copy it to the watch over USB, and select the face. See [Install a prebuilt file](#install-a-prebuilt-file-easiest).

## Default display

The local clock hands and altitude scale are shown by default. The face background is pure black. The date appears in a compact black inset window with a recessed, shadowed gray bevel; temperature and altitude appear near six o'clock. Temperature and altitude readouts use the same scaled 20-point font, and the date uses the radial-label font. Battery charge is shown without text in a recessed window at nine o'clock that mirrors the date window at the same size: a bar that shrinks from full width as charge falls, green above 20%, yellow at 20% or less, and red at 10% or less. The altitude scale has no outer rim circle, uses 16-point labels, and the clock face is scaled to 96% so the GMT/compass band between the clock face and altitude ring is wider. Readouts are drawn beneath the moving time hands. Temperature defaults to Fahrenheit and altitude to feet. The altitude ring auto-ranges across 0–10,000 ft, 10,000–20,000 ft, and 20,000–30,000 ft, with hysteresis around each boundary; its annular-sector pointer has a black radial reference line, an inner arc at the tick ends, and an outer arc inside the display rim.

The watch-face settings menu provides selections for Secondary GMT, Temperature units (Fahrenheit or Centigrade), Altitude units (feet or meters), and Pointer color. When meters are selected, the altitude ring auto-ranges across 0–3,000 m, 3,000–6,000 m, and 6,000–9,000 m, labeling each range in 300 m increments, with hysteresis at each boundary and a pointer clamped to 0–9,000 m. The configurable pointer color theme also sets the colored outline of the gradually tapered, white-interior hour and minute hands, which end in a sharp point. The minute hand reaches close to the minute ticks, while the hour hand reaches close to the inner extent of the hour numerals. Flightline uses amber, Arctic uses cyan, and Monochrome uses off-white. The red second hand has a short white tip. The clock track uses flat-ended minute bars, a split 12 o'clock index, and stronger five- and quarter-hour marks; the hour numerals use a bold sans-serif font. The secondary-city pointer is **Off** by default; choose a city to show its DST-aware time as a pointer. A green compass pointer is available on Fēnix 8/9 builds. The pressure arrow appears only when the watch has sufficient pressure-history samples; unavailable weather or sensor values are omitted rather than fabricated.

## Screenshots

Simulator renders of the current build, one per watch family.

**Fēnix 7 Pro** (260 px MIP). The secondary city is off by default, so there is no secondary-city pointer. The Fēnix 7 build has no live compass, so there is no compass pointer or compass letters either.

![Fēnix 7 Pro simulator screenshot](docs/images/fenix7.png)

**Fēnix 8 47mm** (454 px AMOLED), with the compass pointer enabled (heading NW, 315°), the dim compass letters, and the degree readout. The secondary city is off by default, so there is no secondary-city pointer.

![Fēnix 8 47mm simulator screenshot with compass pointer](docs/images/fenix8.png)

**Fēnix 9 Pro 51mm** (466 px AMOLED), with the green compass pointer (heading NW, 315°) and the secondary city set to Tokyo (yellow AM pointer). The altitude is 20,310 ft, so the altitude ring has toggled up to the 20,000–30,000 ft scale (switching happens above 10,250 ft and 20,250 ft, and back below 9,750 ft and 19,750 ft) while the Tokyo pointer stays active.

![Fēnix 9 Pro 51mm simulator screenshot with compass and Tokyo secondary-city pointers](docs/images/fenix9.png)

## Reading the face

- **Time:** the white hands with a colored outline show local hours and minutes; the thin red hand shows seconds.
- **Altitude:** the outer ring is the altitude scale, and its pointer shows current altitude. The ring auto-ranges (0–10,000, 10,000–20,000 and 20,000–30,000 ft, or 0–9,000 m in 3,000 m steps). The digital altitude is shown below the temperature.
- **Date and battery:** the window at three o'clock shows the day of the month. The matching window at nine o'clock is the battery gauge: a full green bar means full charge, it shortens as charge drops, turns yellow at 20% or less, and turns red at 10% or less. It shows no text.
- **Secondary city (optional):** choose a city in the settings and a yellow (AM) or red (PM) triangle between the clock face and the altitude ring points to that city's time on the 12-hour dial. On Fēnix 8/9 a green triangle marks compass heading, with dim N/NE/E/SE/S/SW/W/NW letters in the same band and the heading below the 12 in the same green, as whole degrees from 0 to 359 (0° = true north, 90° = east, 180° = south, 270° = west). The temperature reads like `63°F`, and the digital altitude is drawn in the same gold as the altitude pointer.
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
- Device definitions for the Fēnix 7, 8 and 9 products (downloaded through the SDK Manager)
- Java (a 64-bit JRE or JDK, version 8 or later), which the Monkey C compiler runs on
- A developer signing key for signed deployment builds
- Visual Studio Code with the Garmin Monkey C extension is optional but useful for editing and product management

There are no third-party package dependencies.

## Setup

These steps are for Windows; macOS and Linux are the same apart from paths and shell syntax.

1. **Install Java.** Install a 64-bit JRE or JDK (8 or later) and confirm `java -version` works in a new terminal.
2. **Install the SDK Manager.** Download the Connect IQ SDK Manager from <https://developer.garmin.com/connect-iq/sdk/>, run it, and sign in with a Garmin account.
3. **Download the SDK.** In the SDK Manager, download SDK **9.3.0** and set it as the current SDK. It is installed under `%APPDATA%\Garmin\ConnectIQ\Sdks\`.
4. **Download device definitions.** In the SDK Manager's **Devices** tab, download the Fēnix 7, Fēnix 8 and Fēnix 9 devices (or just the ones you plan to build for). A build fails with an unknown-product error if the device is missing.
5. **Put the SDK tools on your PATH.** Add the SDK's `bin` folder to `PATH` so `monkeyc.bat`, `monkeydo.bat` and `connectiq.bat` run from any folder. For example, in PowerShell:

   ```powershell
   $sdk = Get-ChildItem "$env:APPDATA\Garmin\ConnectIQ\Sdks" | Sort-Object Name | Select-Object -Last 1
   $env:PATH += ";$($sdk.FullName)\bin"
   monkeyc.bat --version
   ```

   That change lasts for the current terminal only. Add the folder permanently in Windows **Environment Variables** to keep it.
6. **Create a developer key.** Every build is signed with a private key named `developer_key` in the project root. Either run **Monkey C: Generate a Developer Key** from the VS Code command palette, or use OpenSSL:

   ```powershell
   openssl genrsa -out developer_key.pem 4096
   openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key -nocrypt
   ```

   Keep the key. A watch face published to the store must always be signed with the same key, and the key is excluded from Git, so never commit or share it. Sideloaded builds can use any key.
7. **Optional: VS Code.** Install the **Monkey C** extension from the Marketplace, open the project folder, and run **Monkey C: Verify Installation** from the command palette. It finds the SDK and points the extension at your developer key.
8. **Check the setup.** Run the development build below. It should end with `BUILD SUCCESSFUL`. Start the simulator with `connectiq.bat`, then run `monkeydo.bat bin\fenix7pronowifi-check.prg fenix7pronowifi` to see the face.

If you keep the key elsewhere, change the `-y` argument in the build commands.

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

### Install a prebuilt file (easiest)

The [`prebuilt/`](./prebuilt) folder holds a release build for each supported watch, named `SummitGMTAltimeter-<product>.prg`. No SDK, Java or developer key is needed.

1. Find your watch in the table below and download that one file (on GitHub, open the file and choose **Download raw file**, or clone the repository).
2. Connect the watch to the computer with its USB cable and copy the file into the watch's `GARMIN\Apps` folder (see [Load it on the watch](#load-it-on-the-watch-developer-sideload) for details).
3. Eject the watch, then [select the watch face](#select-the-watch-face).

Pick the exact file for your model; a file built for a different product may not run. Only the Fēnix 7 Pro (no Wi-Fi) build has been run on a physical watch; the others are built from the same source and have been checked only in the simulator or not at all.

| Watch | File |
| --- | --- |
| Fēnix 7 / quatix 7 | `SummitGMTAltimeter-fenix7.prg` |
| Fēnix 7S | `SummitGMTAltimeter-fenix7s.prg` |
| Fēnix 7X / tactix 7 / quatix 7X Solar / Enduro 2 | `SummitGMTAltimeter-fenix7x.prg` |
| Fēnix 7 Pro | `SummitGMTAltimeter-fenix7pro.prg` |
| Fēnix 7S Pro | `SummitGMTAltimeter-fenix7spro.prg` |
| Fēnix 7X Pro | `SummitGMTAltimeter-fenix7xpro.prg` |
| Fēnix 7 Pro Solar Edition (no Wi-Fi) | `SummitGMTAltimeter-fenix7pronowifi.prg` |
| Fēnix 7X Pro Solar Edition (no Wi-Fi) | `SummitGMTAltimeter-fenix7xpronowifi.prg` |
| Fēnix 8 43 mm | `SummitGMTAltimeter-fenix843mm.prg` |
| Fēnix 8 47 mm / 51 mm, tactix 8, quatix 8 | `SummitGMTAltimeter-fenix847mm.prg` |
| Fēnix 8 Pro 47 mm / 51 mm / MicroLED, quatix 8 Pro | `SummitGMTAltimeter-fenix8pro47mm.prg` |
| Fēnix 8 Solar 47 mm | `SummitGMTAltimeter-fenix8solar47mm.prg` |
| Fēnix 8 Solar 51 mm, tactix 8 Solar 51 mm | `SummitGMTAltimeter-fenix8solar51mm.prg` |
| Fēnix 9 43 mm | `SummitGMTAltimeter-fenix943mm.prg` |
| Fēnix 9 47 mm / 51 mm | `SummitGMTAltimeter-fenix947mm.prg` |
| Fēnix 9 Pro 43 mm | `SummitGMTAltimeter-fenix9pro43mm.prg` |
| Fēnix 9 Pro 47 mm | `SummitGMTAltimeter-fenix9pro47mm.prg` |
| Fēnix 9 Pro 51 mm | `SummitGMTAltimeter-fenix9pro51mm.prg` |
| Fēnix 9 Pro Solar 47 mm | `SummitGMTAltimeter-fenix9prosolar47mm.prg` |
| Fēnix 9 Pro Solar 51 mm | `SummitGMTAltimeter-fenix9prosolar51mm.prg` |

Sideloaded watch faces may not appear in the Garmin Connect app's settings; use the on-watch settings menu described below.

The prebuilt files are signed with the author's developer key and may lag behind the source until they are rebuilt (see [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md)).

### Load it on the watch (developer sideload)

1. Use a prebuilt file, or build the `.prg` for your exact watch model (see [Targets](#targets) and [Build](#build)). A `.prg` built for a different product may not run.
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

- **On the watch:** open the same watch face menu (hold **UP** while the face is showing), select SummitGMTAltimeter, and choose its settings or customize option. This opens the face's own **Settings** menu with four items:
  - **Secondary GMT:** choose **Off** (default) or a city to show its time as a pointer.
  - **Temperature:** Fahrenheit or Centigrade.
  - **Altitude:** Feet or Meters.
  - **Pointer color:** Flightline (amber), Arctic (cyan) or Monochrome (off-white).
- **In the Garmin Connect app on your phone:** open the device, go to **Watch Faces**, select SummitGMTAltimeter, and open **Settings**. It offers the same four settings.

Changes apply to the face immediately.

The `.iq` file is never copied to a watch. It is the signed package you upload to the Connect IQ store, which then delivers the right build to each user's watch through the Connect IQ or Garmin Connect app.

## Data and validation notes

Altitude uses nullable `Activity.getActivityInfo().altitude`. If that is unavailable, the newest `SensorHistory` elevation sample is used only when it is under 30 minutes old; otherwise no altitude is shown. `Sensor.getInfo()` is not called because the `Sensor` permission is not allowed for watch faces. On Fēnix 8/9 the compass heading comes from `Activity` `currentHeading`, falling back to `Position` heading. See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) for developer notes. Temperature is read from nullable cached weather conditions. Pressure trends use `SensorHistory` when enough samples are available.

Fēnix 7 Pro No Wi-Fi, Fēnix 8 47 mm, and Fēnix 9 Pro 51 mm target builds succeed without warnings, and all 30 simulator tests pass on the Fēnix 7 Pro (27 logic tests covering city selection and time conversion, imperial and metric altitude ranges and pointer limits, display units and pressure-rate calculations, plus 3 draw smoke tests). A signed Fēnix 7 Pro PRG, including the on-watch Pointer color menu, was run on a physical watch and works. The altitude history fallback (used only when activity altitude is null) and the Fēnix 8/9 compass are not hardware-tested. Physical-device sleep/wake, burn-in, and battery-impact behavior remain untested.

## License

Copyright (c) 2026 mcordery. Licensed under the [PolyForm Noncommercial License 1.0.0](LICENSE). You may use, modify and share this project for noncommercial purposes. Commercial use requires the copyright holder's written permission. Under the license, copies of any part of the project, including modified files, must keep the `Required Notice:` lines (in `LICENSE` and at the top of each source file) and the license terms.

