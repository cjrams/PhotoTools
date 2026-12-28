# Testing

Three layers: package unit tests, app widget tests, and integration tests that
launch the real app (`integration_test/app_test.dart`).

## Unit and widget tests (any OS)
```sh
(cd packages/optical_maths && dart test)
(cd packages/astro_maths && dart test)
flutter test
```

## Integration tests per platform
| Platform | Needs | Command |
|---|---|---|
| macOS | macOS host, Xcode | `flutter test integration_test -d macos` |
| iOS | macOS host, Xcode, iOS simulator runtime | `flutter test integration_test -d <simulator-id>` |
| Android | Android SDK + an emulator (AVD) | `flutter test integration_test -d emulator-5554` |
| Web | Chrome + chromedriver | see below |
| Linux | Linux host (not runnable on macOS) | see below |
| Windows | Windows host (not runnable on macOS) | see below |

### iOS simulator
```sh
xcodebuild -downloadPlatform iOS
xcrun simctl create PhotoToolsSim com.apple.CoreSimulator.SimDeviceType.iPhone-17 <runtime-id>   # xcrun simctl list runtimes
xcrun simctl boot PhotoToolsSim
flutter test integration_test -d <simulator-id>     # flutter devices
```

### Android emulator
```sh
sdkmanager "platform-tools" "emulator" "platforms;android-36" "build-tools;36.0.0" \
  "system-images;android-36;google_apis;arm64-v8a"   # x86_64 image on Intel/Linux hosts
avdmanager create avd -n pt_avd -k "system-images;android-36;google_apis;arm64-v8a" -d pixel_8
emulator -avd pt_avd -no-window -no-audio &          # headless; wait for `adb shell getprop sys.boot_completed` = 1
flutter test integration_test -d emulator-5554
```

### Web (chromedriver from npm)
```sh
npx @puppeteer/browsers install chromedriver@stable   # must match the installed Chrome major version
chromedriver --port=4444 &
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart -d web-server --browser-name=chrome --headless
```

### Linux (run on a Linux machine or CI)
```sh
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev xvfb
flutter config --enable-linux-desktop
xvfb-run -a flutter test integration_test -d linux   # xvfb gives a virtual display on headless hosts
```

### Windows (run on a Windows machine or CI)
Requires Visual Studio 2022 with the "Desktop development with C++" workload.
```powershell
flutter config --enable-windows-desktop
flutter test integration_test -d windows
```

### CI (see .github/workflows/ci.yml for the live jobs; example for desktop)
```yaml
integration-linux:
  runs-on: ubuntu-latest
  steps:
    - uses: actions/checkout@v4
    - uses: subosito/flutter-action@v2
      with: { channel: stable }
    - run: sudo apt-get update && sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev xvfb
    - run: flutter pub get
    - run: xvfb-run -a flutter test integration_test -d linux
integration-windows:
  runs-on: windows-latest
  steps:
    - uses: actions/checkout@v4
    - uses: subosito/flutter-action@v2
      with: { channel: stable }
    - run: flutter pub get
    - run: flutter test integration_test -d windows
```

## Notes
- The location button is only exercised with a fake locator in widget tests;
  real GPS needs a device or emulator with a mock location set.
- Linux/Windows have no location backend for `geolocator` on some setups;
  the button reports an error message instead of crashing.
