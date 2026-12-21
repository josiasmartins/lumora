<div align="center">

# ☀️ Lumora

**A simple, beautiful blue-light filter for more comfortable nights.**

Flutter · Android

<img src="docs/screenshot.png" width="260" alt="Lumora home screen with the filter on" />

</div>

## Features

- Draws a warm amber filter over the **whole screen** (above any app, status and navigation bars included) to cut blue light.
- Two controls: **blue-light reduction** and **screen dimming**.
- Three ready-made scenes: *Entardecer* (dusk), *Leitura* (reading) and *Madrugada* (late night).
- **Automatic schedule**: turns on and off by itself (for example 20:00 to 07:00), even with the app closed and after the phone restarts.
- **Smart adjustment**: inside the schedule the strength follows the night. It starts at about 20% filter, climbs to a ceiling of 70% filter and 20% dimming in the middle of the night, and eases off over the last hour. Colour and brightness go down together, which is what the melatonin research supports.
- Sliders apply **live** while you drag, not only when you let go.
- Remembers your settings and brings the filter back when you reopen the app.
- Works in **portrait and landscape**: the overlay is resized whenever the screen rotates.
- **Pause from the notification** ("Pausar 2 min"): some system screens, such as the *Display over other apps* permission page, refuse taps while any overlay is on top. Lumora hides itself for a couple of minutes and comes back on its own. It also pauses itself when you open those permission pages from the app.
- A "What does the science say?" sheet with the evidence and its sources.

> The interface is in Brazilian Portuguese.

## What the science says (honest summary)

| Topic | Evidence |
|-------|----------|
| **Sleep** | Evening screen light can suppress melatonin and delay the body clock. Lowering blue light *and* brightness at night is reasonable. Changing only the colour helps little; lowering brightness as well is what counts ([study](https://pubmed.ncbi.nlm.nih.gov/36854795/)). |
| **Eyes** | The [2022 Cochrane review](https://www.cochrane.org/CD013244) found no clear benefit of blue-light filtering against eye strain and no proof of retinal protection. Breaks (the 20-20-20 rule) help more. |
| **Skin** | Lab studies with *intense* visible light show pigmentation in darker skin. There is no evidence that screens cause skin damage. |
| **Dark circles** | They have many causes (genetics, pigmentation, blood vessels, puffiness). No review we found blames screens; sleeping well helps the most. [Review](https://pubmed.ncbi.nlm.nih.gov/26962392/) |

> Lumora is a comfort tool, not a medical device.

## Getting started

Requirements: [Flutter](https://docs.flutter.dev/get-started/install) and an Android device or emulator.

```bash
flutter pub get
flutter run
```

On first launch the app asks for the **"Display over other apps"** permission. A short guide explains where to find Lumora in the list (Android has no "select all").

## Project layout

```
lib/
├── main.dart              # entry point
├── app.dart               # MaterialApp
├── core/                  # theme, time formatting, widget keys used by the tests
├── models/                # Preset
├── data/                  # native bridge (MethodChannel) and local storage
├── controllers/           # FilterController: state and rules
├── screens/               # HomeScreen, science sheet
└── widgets/               # reusable pieces (power button, cards, sliders...)
android/app/src/main/kotlin/com/lumora/lumora/
├── MainActivity.kt        # MethodChannel handler
├── OverlayService.kt      # foreground service that draws the filter and runs the schedule
├── Config.kt              # persisted native config and the smart-adjustment curve
└── BootReceiver.kt        # restores the filter after a reboot
test/                      # unit tests for the controller
integration_test/          # end-to-end tests (real app, real native service)
tool/e2e.ps1               # runs the whole end-to-end battery on an emulator
```

## Tests

### Unit tests

```bash
flutter test
```

### End-to-end tests

These tests open the **real app** on an Android device or emulator, so the Flutter UI, the `MethodChannel` and the Kotlin foreground service all run for real. Nothing is faked. Each test starts and ends from a clean device (preferences wiped, filter off), and the tests read the *native* state back to check what the overlay is really doing. Time-dependent behaviour (schedule, smart curve) is tested with windows placed relative to "now", because the clock of a device cannot be changed.

One file per area, shared helpers in `integration_test/support/`:

| File | What it covers |
|------|----------------|
| `app_basics_test.dart` | Home screen, factory defaults, the science sheet and its sources |
| `manual_mode_test.dart` | Power button turns the real overlay on and off; state survives reopening the app |
| `presets_and_sliders_test.dart` | Each preset; sliders change the overlay **live while dragging**; values are saved |
| `schedule_test.dart` | Turns on inside the window, stays off outside, crosses midnight, power-button override, switching it off, persistence, time picker |
| `smart_adjustment_test.dart` | The night curve (start, ramp, 70%/20% peak, fade) checked against an independent implementation; never above the ceiling; turning it off returns to the sliders |
| `pause_test.dart` | Pause hides the overlay and it returns by itself; touching the app ends the pause |
| `permission_denied_test.dart` | Without the overlay permission: banner, guide dialog, nothing turns on |

Run everything (emulator only) with one command:

```powershell
./tool/e2e.ps1
```

On top of the Dart tests, the script checks what only `adb` can see:

- the overlay window covers the whole display in portrait, landscape, reverse landscape and back to portrait;
- the **Pausar 2 min** button in the notification hides the filter, and it returns by itself two minutes later (`-SkipResume` skips that wait);
- the permission-denied run, by revoking the permission through `appops`.

To run only the app tests on a device that already has the permission granted:

```bash
flutter test integration_test/all_tests.dart -d <device>
flutter test integration_test/schedule_test.dart -d <device>   # a single area
```

> `tool/e2e.ps1` refuses to run on a physical phone: it grants and revokes permissions and rotates the screen, which should only happen on a test device.

On GitHub, every push runs `flutter analyze` and the unit tests (`.github/workflows/tests.yml`). The end-to-end battery needs an Android device, so it runs on your machine.

## How it works

- The filter is an application-overlay window drawn by a foreground service, with two layers: a warm amber one and a black one for dimming. It is not focusable or touchable, and its window opacity is capped at 0.8 so Android 12+ lets taps through (layer opacity is compensated to keep the same look).
- The schedule and the smart curve are evaluated natively, once a minute and on screen-on and time changes, with no alarms and no exact-alarm permission, so they keep working with the app closed. A boot receiver restores everything after a reboot.
- Flutter talks to Android over the `lumora/overlay` channel; the controller (`ChangeNotifier`) keeps the rules out of the widgets.
