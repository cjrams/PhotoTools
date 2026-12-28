import 'dart:math' as math;

import 'angles.dart';
import 'body.dart';
import 'coordinates.dart';
import 'julian.dart';
import 'sidereal.dart';

/// Result of a rise/transit/set search. Times are UTC; a null rise/set means
/// the body does not cross the horizon (circumpolar or never rises) that day.
class RiseTransitSet {
  const RiseTransitSet({this.rise, this.transit, this.set});
  final DateTime? rise;
  final DateTime? transit;
  final DateTime? set;
}

/// Rising, transit and setting (Meeus ch. 15), solved by iterating the body's
/// actual position rather than interpolating from three days.
abstract final class RiseTransitSetCalculator {
  /// Events for the UT day starting at [dayUtc] (midnight UTC) at
  /// [longitude] (east positive) and [latitude]. [h0] overrides the body's
  /// standard altitude (e.g. -6 for civil twilight).
  static RiseTransitSet compute(
    CelestialBody body, {
    required DateTime dayUtc,
    required double longitude,
    required double latitude,
    double? h0,
  }) {
    final jd0 = Julian.fromCalendar(
      dayUtc.year,
      dayUtc.month,
      dayUtc.day.toDouble(),
    );

    Equatorial posAt(double jdUt) => body.position(Julian.toJde(jdUt));
    double hourAngle(double jdUt, Equatorial p) =>
        normalize180(Sidereal.apparentGreenwich(jdUt) + longitude - p.ra);

    // Transit: H = 0.
    var m = 0.5;
    for (var i = 0; i < 6; i++) {
      final p = posAt(jd0 + m);
      m -= hourAngle(jd0 + m, p) / 360.985647;
    }
    final transitM = m;
    final pT = posAt(jd0 + transitM);
    final target = h0 ?? body.standardAltitude(pT);

    double? solve(double sign) {
      final cosH0 =
          (sinD(target) - sinD(latitude) * sinD(pT.dec)) /
          (cosD(latitude) * cosD(pT.dec));
      if (cosH0.abs() > 1) return null;
      var mm = transitM + sign * math.acos(cosH0) * radToDeg / 360;
      for (var i = 0; i < 8; i++) {
        final jd = jd0 + mm;
        final p = posAt(jd);
        final h = hourAngle(jd, p);
        final alt = Coordinates.equatorialToHorizontal(
          p,
          Sidereal.apparentGreenwich(jd) + longitude,
          latitude,
        ).altitude;
        final denom = 360 * cosD(p.dec) * cosD(latitude) * sinD(h);
        if (denom.abs() < 1e-12) return null;
        mm += (alt - target) / denom;
      }
      return mm;
    }

    DateTime? toTime(double? mm) =>
        mm == null ? null : Julian.toDateTime(jd0 + mm);

    return RiseTransitSet(
      rise: toTime(solve(-1)),
      transit: toTime(transitM),
      set: toTime(solve(1)),
    );
  }
}
