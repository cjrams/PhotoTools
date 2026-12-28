import 'angles.dart';
import 'body.dart';
import 'coordinates.dart';
import 'julian.dart';
import 'nutation.dart';

/// The Sun, low-accuracy method (Meeus ch. 25): ~0.01° in longitude.
class Sun implements CelestialBody {
  const Sun();

  /// Apparent ecliptic longitude (deg) and distance (AU) at [jde].
  ({double lon, double distance, double trueLon}) ecliptic(double jde) {
    final t = Julian.centuries(jde);
    final l0 = normalize360(280.46646 + 36000.76983 * t + 0.0003032 * t * t);
    final m = normalize360(357.52911 + 35999.05029 * t - 0.0001537 * t * t);
    final e = 0.016708634 - 0.000042037 * t - 0.0000001267 * t * t;
    final c =
        (1.914602 - 0.004817 * t - 0.000014 * t * t) * sinD(m) +
        (0.019993 - 0.000101 * t) * sinD(2 * m) +
        0.000289 * sinD(3 * m);
    final trueLon = l0 + c;
    final v = m + c;
    final r = 1.000001018 * (1 - e * e) / (1 + e * cosD(v));
    final omega = 125.04 - 1934.136 * t;
    final lon = trueLon - 0.00569 - 0.00478 * sinD(omega);
    return (
      lon: normalize360(lon),
      distance: r,
      trueLon: normalize360(trueLon),
    );
  }

  @override
  Equatorial position(double jde) {
    final s = ecliptic(jde);
    final omega = 125.04 - 1934.136 * Julian.centuries(jde);
    final eps = Nutation.meanObliquity(jde) + 0.00256 * cosD(omega);
    final eq = Coordinates.eclipticToEquatorial(s.lon, 0, eps);
    return Equatorial(eq.ra, eq.dec, s.distance);
  }

  /// Equation of time in minutes (Meeus ch. 28) at [jde].
  double equationOfTimeMinutes(double jde) {
    final t = Julian.centuries(jde);
    final l0 = normalize360(
      280.4664567 + 360007.6982779 * t / 10 + 0.03032028 * t * t / 100,
    );
    final eq = position(jde);
    final dPsi = Nutation.arcsec(jde).dPsi / 3600;
    final e = normalize180(
      l0 - 0.0057183 - eq.ra + dPsi * cosD(Nutation.trueObliquity(jde)),
    );
    return e * 4;
  }

  @override
  double standardAltitude(Equatorial position) => -0.8333;
}
