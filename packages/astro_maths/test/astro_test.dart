import 'package:astro_maths/astro_maths.dart';
import 'package:test/test.dart';

// Reference values are Meeus' worked examples (Astronomical Algorithms, 2nd ed.).
void main() {
  test('Ex. 7.a Julian Day', () {
    expect(Julian.fromCalendar(1957, 10, 4.81), closeTo(2436116.31, 1e-6));
    expect(Julian.fromCalendar(333, 1, 27.5), closeTo(1842713.0, 1e-6));
    expect(Julian.fromCalendar(2000, 1, 1.5), 2451545.0);
  });

  test('JD <-> DateTime round trip', () {
    final t = DateTime.utc(2026, 12, 28, 11, 15, 30);
    expect(
      Julian.toDateTime(Julian.fromDateTime(t))
          .difference(t)
          .inMilliseconds
          .abs(),
      lessThan(2),
    );
  });

  test('Ex. 12.a/b sidereal time', () {
    final jd0 = Julian.fromCalendar(1987, 4, 10);
    // 13h10m46.3668s
    expect(Sidereal.meanGreenwich(jd0), closeTo(197.693195, 1e-5));
    final jd = Julian.fromCalendar(1987, 4, 10 + 19 / 24 + 21 / 1440);
    // 8h34m57.0896s
    expect(Sidereal.meanGreenwich(jd), closeTo(128.737873, 1e-5));
  });

  test('Ex. 22.a obliquity and nutation', () {
    final jde = Julian.fromCalendar(1987, 4, 10);
    // 23°26'27.407"
    expect(Nutation.meanObliquity(jde), closeTo(23.4409464, 1e-6));
    final n = Nutation.arcsec(jde);
    expect(n.dPsi, closeTo(-3.788, 0.6)); // low-accuracy series
    expect(n.dEps, closeTo(9.443, 0.2));
  });

  test('Ex. 13.a ecliptic -> equatorial', () {
    final eq = Coordinates.eclipticToEquatorial(
      113.215630,
      6.684170,
      23.4392911,
    );
    expect(eq.ra, closeTo(116.328942, 1e-5));
    expect(eq.dec, closeTo(28.026183, 1e-5));
  });

  test('Ex. 25.a Sun on 1992-10-13 0h TD', () {
    final jde = Julian.fromCalendar(1992, 10, 13);
    const sun = Sun();
    final s = sun.ecliptic(jde);
    expect(s.lon, closeTo(199.90895, 2e-4));
    expect(s.distance, closeTo(0.99766, 1e-5));
    final eq = sun.position(jde);
    expect(eq.ra, closeTo(198.38083, 2e-3));
    expect(eq.dec, closeTo(-7.78507, 2e-3));
  });

  test('equation of time (Ex. 28.a ~ +13.7 min, 1992-10-13)', () {
    expect(
      const Sun().equationOfTimeMinutes(Julian.fromCalendar(1992, 10, 13)),
      closeTo(13.7, 0.1),
    );
  });

  test('Sun rise/transit/set at Madrid, 2026-06-21', () {
    final r = RiseTransitSetCalculator.compute(
      const Sun(),
      dayUtc: DateTime.utc(2026, 6, 21),
      longitude: -3.7038,
      latitude: 40.4168,
    );
    // Sunrise ~04:48 UTC, solar noon ~12:16 UTC, sunset ~19:49 UTC (21:49 CEST).
    expect(r.rise!.hour * 60 + r.rise!.minute, closeTo(4 * 60 + 48, 4));
    expect(r.transit!.hour * 60 + r.transit!.minute, closeTo(12 * 60 + 16, 3));
    expect(r.set!.hour * 60 + r.set!.minute, closeTo(19 * 60 + 49, 4));
  });

  test('polar night has no rise/set', () {
    final r = RiseTransitSetCalculator.compute(
      const Sun(),
      dayUtc: DateTime.utc(2026, 12, 21),
      longitude: 25,
      latitude: 80,
    );
    expect(r.rise, isNull);
    expect(r.set, isNull);
    expect(r.transit, isNotNull);
  });
}
