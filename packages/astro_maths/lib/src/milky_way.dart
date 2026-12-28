import 'coordinates.dart';
import 'fixed_star.dart';
import 'julian.dart';
import 'moon.dart';
import 'sun.dart';

/// Best window for photographing the Milky Way core on one night.
class MilkyWayWindow {
  const MilkyWayWindow({
    required this.start,
    required this.end,
    required this.peakAltitude,
    required this.moonIlluminatedFraction,
    required this.moonUpFraction,
  });

  /// UTC start/end of the window (Sun below −18° and core above the minimum
  /// altitude).
  final DateTime start;
  final DateTime end;

  /// Highest core altitude during the window, degrees.
  final double peakAltitude;

  /// Moon illuminated fraction (0–1) at the middle of the window.
  final double moonIlluminatedFraction;

  /// Fraction of the window during which the Moon is above the horizon.
  final double moonUpFraction;

  Duration get duration => end.difference(start);

  /// True if the Moon is dim or mostly absent during the window.
  bool get isMoonFriendly =>
      moonUpFraction < 0.1 || moonIlluminatedFraction < 0.25;
}

abstract final class MilkyWayVisibility {
  /// Finds the longest dark-sky window with the Galactic Centre above
  /// [minAltitude] on the night that follows local noon of [dayUtc]'s date,
  /// or null if there is none. Samples every [stepMinutes].
  static MilkyWayWindow? bestWindow({
    required DateTime dayUtc,
    required double longitude,
    required double latitude,
    double minAltitude = 10,
    int stepMinutes = 5,
  }) {
    const sun = Sun();
    const moon = Moon();
    const core = FixedStar.galacticCentre;

    final noon =
        Julian.fromCalendar(dayUtc.year, dayUtc.month, dayUtc.day.toDouble()) +
        (12 - longitude / 15) / 24;
    final steps = 24 * 60 ~/ stepMinutes;

    int? runStart, bestStart, bestEnd;
    for (var i = 0; i <= steps; i++) {
      final jd = noon + i * stepMinutes / 1440;
      final jde = Julian.toJde(jd);
      final sunAlt = Coordinates.altitude(
        sun.position(jde),
        jd,
        longitude,
        latitude,
      );
      final gcAlt = Coordinates.altitude(
        core.position(jde),
        jd,
        longitude,
        latitude,
      );
      final ok = i < steps && sunAlt < -18 && gcAlt > minAltitude;
      if (ok) {
        runStart ??= i;
      } else if (runStart != null) {
        if (bestStart == null || i - runStart > bestEnd! - bestStart) {
          bestStart = runStart;
          bestEnd = i;
        }
        runStart = null;
      }
    }
    if (bestStart == null || bestEnd == null) return null;

    var peak = -90.0;
    var moonUp = 0;
    final n = bestEnd - bestStart;
    for (var i = bestStart; i < bestEnd; i++) {
      final jd = noon + i * stepMinutes / 1440;
      final jde = Julian.toJde(jd);
      final alt = Coordinates.altitude(
        core.position(jde),
        jd,
        longitude,
        latitude,
      );
      if (alt > peak) peak = alt;
      final moonAlt = Coordinates.altitude(
        moon.position(jde),
        jd,
        longitude,
        latitude,
      );
      if (moonAlt > 0) moonUp++;
    }
    final midJd = noon + (bestStart + n / 2) * stepMinutes / 1440;
    return MilkyWayWindow(
      start: Julian.toDateTime(noon + bestStart * stepMinutes / 1440),
      end: Julian.toDateTime(noon + bestEnd * stepMinutes / 1440),
      peakAltitude: peak,
      moonIlluminatedFraction: moon.illuminatedFraction(Julian.toJde(midJd)),
      moonUpFraction: moonUp / n,
    );
  }

  /// Scans nights from [fromUtc] (inclusive) for up to [searchDays] and
  /// returns up to [count] nights that have a window. With [moonFriendly]
  /// only nights where the Moon does not spoil the view are kept. A coarse
  /// step keeps the scan cheap; results are keyed by the night's date.
  static List<MapEntry<DateTime, MilkyWayWindow>> nextNights({
    required DateTime fromUtc,
    required double longitude,
    required double latitude,
    int count = 5,
    int searchDays = 400,
    bool moonFriendly = true,
    double minAltitude = 10,
  }) {
    final out = <MapEntry<DateTime, MilkyWayWindow>>[];
    final first = DateTime.utc(fromUtc.year, fromUtc.month, fromUtc.day);
    for (var d = 0; d < searchDays && out.length < count; d++) {
      final day = first.add(Duration(days: d));
      final w = bestWindow(
        dayUtc: day,
        longitude: longitude,
        latitude: latitude,
        minAltitude: minAltitude,
        stepMinutes: 15,
      );
      if (w != null && (!moonFriendly || w.isMoonFriendly)) {
        out.add(MapEntry(day, w));
      }
    }
    return out;
  }
}
