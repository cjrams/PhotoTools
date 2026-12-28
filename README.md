# PhotoTools

Flutter rewrite of [PhotoDroid](../PhotoDroid): photography & astrophotography calculators for Android, iOS, macOS, Web, Windows and Linux.

- Same algorithms as PhotoDroid (OpticalMaths + AA+ astronomical algorithms), implemented in pure Dart.
- Modern Material 3 adaptive UI.
- New tools: EV, ND filters, NPF rule, golden/blue hour, Milky Way & planets, timelapse, gear database, AR planner, flash, weather/Bortle.

See [docs/PLAN.md](docs/PLAN.md) for the implementation plan.

## Credits
Astronomical algorithms are implemented from Jean Meeus' *Astronomical Algorithms* (2nd ed.). AA+ by PJ Naughter (http://www.naughter.com/aa.html) is used only as a numerical reference for tests; no AA+ source is included.

## Development
```sh
flutter pub get
flutter test                                   # app tests
flutter test integration_test -d macos         # runs the real app on macOS
flutter test integration_test -d <ios-simulator-id | emulator-5554>   # iOS / Android emulators
# web: start chromedriver (npx @puppeteer/browsers install chromedriver@stable), then
chromedriver --port=4444 &
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d web-server --browser-name=chrome --headless
# Linux and Windows integration tests run only on their own OS (not locally on macOS)
(cd packages/optical_maths && dart test)       # optical formulas (legacy PhotoDroid parity)
(cd packages/astro_maths && dart test)         # Meeus worked examples
flutter run -d chrome
```

## Status
- [x] `optical_maths`: hyperfocal/DoF, FOV, long exposure, flash, pixel scale, limiting magnitude
- [x] `astro_maths`: Julian Day, ΔT, sidereal time, nutation (low accuracy), Sun, rise/transit/set
- [x] App shell (Material 3), Hyperfocal & DoF screen, Sun times screen
- [x] Moon (Meeus ch. 47/48/49), full IAU 1980 nutation, moon/FOV/exposure/pixel/limiting-magnitude/min-distance screens
- [x] New tools: EV, ND filter, 500/NPF star trails, timelapse, flash
- [x] Camera database with picker on FOV, pixel resolution and star-trail screens
- [x] GitHub Actions CI (package tests, app tests, web build)
- [x] Saved settings: observer location and last camera
- [x] Milky Way core visibility (planets deferred)
- [ ] Sun/Moon AR planner, Bortle/weather, l10n

Series tables (Moon ch. 47, nutation ch. 22) were transcribed programmatically from [soniakeys/meeus](https://github.com/soniakeys/meeus) (MIT, Copyright 2013 Sonia Keys); the algorithms themselves are written independently from the book.
