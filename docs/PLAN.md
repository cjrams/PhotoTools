# PhotoTools — Flutter rewrite of PhotoDroid

## Problem
PhotoDroid is a legacy Android-only (Eclipse/Java + JNI C++) app. Replace it with **PhotoTools** in `/Users/cjrams/Clones/PhotoTools`: a modern Flutter app (Android, iOS, macOS, Web, Windows, Linux) reusing the same algorithms, a modern Material 3 UI, and more photographic tools.

## Current state (analysed)
- `PhotoDroid/OpticalMaths/src` (C++): Hyperfocal, DoF, Near/Far limit, LongTimeExposure (ISO/f-stop equivalence), FieldOfView (1D/2D, inverse focal length), MinimumObjectDistance, crop factor, equivalent focal length, FlashDistance/Aperture, PixelResolution, LimitingMagnitude. Unit tests in `OpticalMaths/UnitTests`.
- `PhotoDroid/AstronomicalMaths/src`: sun/moon rise/set/transit, alt/az, moon phases, Julian date; backends NOAA, ServiAstro, AA+ (`src/AA/*`, selectable).
- `PhotoDroid/Ecplipse` (Java UI): 9 calculators (FOV photo/astro, hyperfocal, long exposure, min distance, pixel resolution, limiting magnitude, sun & moon ephemerides), wheel pickers (kankan), ads/Countly/OpenUDID (drop).
- `../AA/aaplus` = AA+ C++ (PJ Naughter, v2.75; license: binary redistribution OK, source redistribution only of unmodified upstream versions). `../astronomicalalgorithms/aawrapper` = C wrapper for Android.
- Flutter/Dart not installed locally.

## Decisions (confirmed)
- **Engine:** pure Dart (no FFI), implemented **from the book** (Jean Meeus, *Astronomical Algorithms*, 2nd ed.) chapter by chapter, not by translating AA+ source. AA+ C++ (`../AA`) is used only as a numerical reference oracle in tests (fixtures), and Meeus' worked examples are the primary test vectors.
- **Platforms:** Android, iOS, macOS, Web, Windows, Linux.
- **Repo:** create folder, `git init`, and GitHub remote `cjrams/PhotoTools`.
- **New tools:** Exposure/EV, ND filter, 500/NPF star-trail rule, golden/blue hour & twilight, Milky Way/planet visibility, star-trail/timelapse, camera & lens DB, Sun/Moon AR/compass planner, flash/guide number, weather/light-pollution (Bortle).

## Plan

### Phase 0 — Bootstrap (first action after approval)
1. Install Flutter SDK (stable) if absent; `flutter doctor`.
2. `mkdir ../PhotoTools`; `flutter create --org com.cjrams --project-name phototools --platforms=android,ios,macos,web,windows,linux .`
3. `git init -b main`; add `README.md` (purpose, link to PhotoDroid/AA+ credits), `LICENSE`, `.gitignore` (Flutter default), AA+ attribution/licence note; initial commit (with Copilot co-author trailer).
4. `gh repo create cjrams/PhotoTools` (ask visibility: private by default) and push.

### Phase 1 — Architecture
Monorepo with Dart packages (melos or pub workspaces):
- `packages/optical_maths` — pure Dart port of OpticalMaths (no Flutter deps).
- `packages/astro_maths` — pure Dart implementation of Meeus chapters (scope v1: Sun + Moon only; planets deferred behind an extension point): dates/Julian/ΔT, sidereal time, nutation, coordinate transforms, Sun (`AASun`, `AAEquationOfTime`), Moon (`AAMoon`, phases, illuminated fraction, `AAParallax`), planets (VSOP87 Mercury–Neptune, Pluto), `AARiseTransitSet`, `AARefraction`, `AAStellarMagnitudes`, Galactic centre/Milky Way coordinates.
- `app/` (or `lib/`) — Flutter UI: feature-first folders, Riverpod state, go_router, `shared_preferences`/drift for persistence, intl/l10n (en, es at minimum).
- Golden test data: generate JSON fixtures from the C++ AA+ (`../AA`) and old unit tests (`OpticalMaths/UnitTests`, `AstronomicalMaths/UnitTests`) → Dart tests must match within tolerance.

### Phase 2 — Port existing calculators (parity)
Hyperfocal/DoF, Field of View (photo + astro, sensor presets), Long-exposure equivalence, Min focus distance, Pixel resolution (arcsec/px), Limiting magnitude, Sun & Moon ephemerides (rise/set/transit, alt/az, phases). Drop NOAA/ServiAstro backends (AA+ only; keep NOAA as optional cross-check in tests).

### Phase 3 — Modern UI/UX
- Material 3 + dynamic colour, light/dark and an astro "red night mode".
- Adaptive layout (bottom nav → rail → sidebar), home dashboard with tool cards, favourites, recent.
- Replace wheel pickers with sliders + stepped chips (stops: f-numbers, ISO, shutter in 1/3 stops), unit toggle (m/ft), live results with visual diagrams (DoF bar, FOV overlay on sensor/sky, moon phase/sun path charts).
- Saved gear profiles (camera/lens/telescope), offline-first, accessibility, localisation.

### Phase 4 — New tools
Exposure/EV & reciprocity; ND filter (stops ↔ factor ↔ time); 500/NPF rule; golden/blue hour & twilight times; Milky Way core & planets visibility windows; star-trail/timelapse interval & clip length; camera & lens database (bundled JSON, sensor size, pixel pitch, crop factor); Sun/Moon AR/compass planner (device sensors, mobile only, graceful fallback on desktop/web); flash guide number; weather + light-pollution/Bortle (Open-Meteo + light-pollution tile/dataset; online, cached, optional).
Location via `geolocator` + manual/map entry; timezone via `timezone` package.

### Phase 5 — Quality & delivery
Unit tests per package, widget + golden tests, `flutter analyze`/`dart format`; GitHub Actions CI (test + build all platforms; deploy web to GitHub Pages); icons/splash; store-readiness checklist; migration notes from PhotoDroid.

## Notes / risks
- AA+ licence: ported code is a derivative; keep copyright headers, credit PJ Naughter, don't redistribute AA+ source; confirm acceptable for a public repo.
- Pure-Dart VSOP87 tables are large; keep tables as const data, only needed series.
- Web has no sensors/AR; Windows/Linux lack compass → feature gating.
- Light-pollution/weather need a data source decision (API keys, rate limits) later.
- Phase 0 is the only part requested "right now"; remaining phases are for later approval.

## Astronomy module map (Meeus, 2nd ed.)
| Chapter | Topic | Used by |
|---|---|---|
| 7, 10 | Julian Day, calendar conversion; Dynamical Time / ΔT | everything |
| 12 | Sidereal time (mean/apparent) | alt/az, rise/set |
| 13 | Coordinate transformations (ecliptic/equatorial/horizontal/galactic) | Milky Way, AR planner |
| 15 | Rising, transit, setting (with refraction h0 = -0.5667°, Sun -0.8333°, Moon via parallax) | ephemerides, golden/blue hour |
| 16 | Atmospheric refraction | alt/az |
| 22 | Nutation & obliquity | apparent positions |
| 25 | Low-accuracy + high-accuracy Sun; 28 Equation of time | Sun ephemerides |
| 47, 48 | Moon position (ELP truncated series), illuminated fraction, position angle | Moon ephemerides |
| 49 | Phases of the Moon | moon phases |
| 32/33 | Planet positions (VSOP87 truncated) | **deferred** (future; extension point only) |
| 41 | Equinoxes/solstices (optional) | extras |
| 9, 17 | Angular separation; magnitudes (planets) | visibility, limiting magnitude |

## Implementation approach (book-based)
1. One Dart file per chapter, each documented with the chapter/equation numbers it implements.
2. Tests first: encode Meeus' worked examples (e.g. 7.a JD of 1957-10-4.81, 12.a sidereal time, 47.a Moon 1992-04-12, 49.a new Moon 1977-02-18, 25.a Sun 1992-10-13) with the book's stated tolerances; then compare against AA+ fixtures over many dates for regression.
3. Series tables (Moon ELP terms, VSOP87 terms, nutation): tables in the book are copyrighted compilations, so source them from public-domain/open data (IMCCE VSOP87 files, Chapront ELP2000-82B, IAU 1980 nutation series) and record the origin; do not copy AA+ table files. Where only a book table exists, the user types/provides it or we use the open source above.
4. Accuracy targets: Sun < 1", Moon < 10" (truncated ELP), rise/set within ~1 min; documented per function.
5. Licence: no AA+ code is reused, so Dart code can carry the project's own licence; README credits Meeus as the source of the methods.

## Scope update: tables for Sun and Moon only
- v1 ships series tables only for: Sun (Ch. 25 low/high accuracy, VSOP87 Earth terms if the high-accuracy path is used), Moon (Ch. 47 ELP terms, Ch. 49 phase corrections), plus nutation (Ch. 22) which both need.
- Planets (Ch. 32/33, VSOP87 per planet), Pluto, satellites and other bodies are **not implemented now**. No planet data is bundled; "Milky Way / planets visibility" ships as Sun/Moon/Milky Way core only, planets added later.
- Room for the future: an abstract `CelestialBody` interface (`Position positionAt(JulianDay jde)` → ecliptic/equatorial) implemented by `Sun` and `Moon`; rise/transit/set, alt/az and visibility code consume only this interface. Planets later = new `Planet` classes + a lazily-loaded data asset (`assets/ephemeris/vsop87_<planet>.json`), no changes to callers.
- Tables live as const Dart or JSON assets per body, so unused bodies add zero app size.

## Progress
Done: repo bootstrap, `optical_maths` (tested against legacy C++ values), `astro_maths` core + Sun + rise/transit/set (tested against Meeus examples 7.a, 12.a/b, 13.a, 22.a, 25.a), Material 3 shell with DoF and Sun screens, web build verified.
Also done: Moon (ch. 47/48/49, tested on Meeus 47.a/48.a/49.a/49.b), full IAU 1980 nutation, all legacy calculators ported with screens.
Next: new tools (EV, ND, NPF, golden/blue hour refinement, timelapse, gear DB, Milky Way, AR planner, flash, weather/Bortle), CI, l10n, persistence.
