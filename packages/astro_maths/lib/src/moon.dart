import 'dart:math' as math;

import 'angles.dart';
import 'body.dart';
import 'coordinates.dart';
import 'julian.dart';
import 'moon_tables.dart';
import 'nutation.dart';
import 'sun.dart';

const double _auKm = 149597870.7;

/// The Moon (Meeus ch. 47, truncated ELP-2000/82): ~10″ in longitude,
/// ~4″ in latitude, ~0.4 km in distance.
class Moon implements CelestialBody {
  const Moon();

  /// Geocentric longitude/latitude (deg, mean equinox of date, no nutation)
  /// and distance (km) at [jde].
  ({double lon, double lat, double distanceKm}) ecliptic(double jde) {
    final t = Julian.centuries(jde);
    double poly(List<double> c) {
      var r = 0.0;
      for (var i = c.length - 1; i >= 0; i--) {
        r = r * t + c[i];
      }
      return r;
    }

    final lp = poly([
      218.3164477,
      481267.88123421,
      -0.0015786,
      1 / 538841,
      -1 / 65194000,
    ]);
    final d =
        poly([
          297.8501921,
          445267.1114034,
          -0.0018819,
          1 / 545868,
          -1 / 113065000,
        ]) *
        degToRad;
    final m =
        poly([357.5291092, 35999.0502909, -0.0001535, 1 / 24490000]) * degToRad;
    final mp =
        poly([
          134.9633964,
          477198.8675055,
          0.0087414,
          1 / 69699,
          -1 / 14712000,
        ]) *
        degToRad;
    final f =
        poly([
          93.272095,
          483202.0175233,
          -0.0036539,
          -1 / 3526000,
          1 / 863310000,
        ]) *
        degToRad;
    final a1 = (119.75 + 131.849 * t) * degToRad;
    final a2 = (53.09 + 479264.29 * t) * degToRad;
    final a3 = (313.45 + 481266.484 * t) * degToRad;
    final e = 1 - 0.002516 * t - 0.0000074 * t * t;
    final lpr = lp * degToRad;

    double eFactor(num mm) => switch (mm.abs()) {
      1 => e,
      2 => e * e,
      _ => 1.0,
    };

    var sl =
        3958 * math.sin(a1) + 1962 * math.sin(lpr - f) + 318 * math.sin(a2);
    var sr = 0.0;
    var sb =
        -2235 * math.sin(lpr) +
        382 * math.sin(a3) +
        175 * math.sin(a1 - f) +
        175 * math.sin(a1 + f) +
        127 * math.sin(lpr - mp) -
        115 * math.sin(lpr + mp);
    for (final r in moonTableA) {
      final arg = d * r[0] + m * r[1] + mp * r[2] + f * r[3];
      final k = eFactor(r[1]);
      sl += r[4] * math.sin(arg) * k;
      sr += r[5] * math.cos(arg) * k;
    }
    for (final r in moonTableB) {
      final arg = d * r[0] + m * r[1] + mp * r[2] + f * r[3];
      sb += r[4] * math.sin(arg) * eFactor(r[1]);
    }
    return (
      lon: normalize360(lp + sl * 1e-6),
      lat: sb * 1e-6,
      distanceKm: 385000.56 + sr * 1e-3,
    );
  }

  /// Apparent geocentric position; [Equatorial.distance] is in AU.
  @override
  Equatorial position(double jde) {
    final m = ecliptic(jde);
    final lon = m.lon + Nutation.arcsec(jde).dPsi / 3600;
    final eq = Coordinates.eclipticToEquatorial(
      lon,
      m.lat,
      Nutation.trueObliquity(jde),
    );
    return Equatorial(eq.ra, eq.dec, m.distanceKm / _auKm);
  }

  /// Horizontal parallax in degrees for a distance in km.
  static double parallax(double distanceKm) =>
      math.asin(6378.14 / distanceKm) * radToDeg;

  /// h0 = 0.7275π − 34′ (Meeus ch. 15).
  @override
  double standardAltitude(Equatorial position) =>
      0.7275 * parallax(position.distance * _auKm) - 0.5667;

  /// Illuminated fraction of the disk, 0–1 (Meeus ch. 48).
  double illuminatedFraction(double jde) {
    final moon = position(jde);
    final sun = const Sun().position(jde);
    final cosPsi =
        sinD(sun.dec) * sinD(moon.dec) +
        cosD(sun.dec) * cosD(moon.dec) * cosD(sun.ra - moon.ra);
    final psi = math.acos(cosPsi.clamp(-1.0, 1.0));
    final dm = moon.distance * _auKm;
    final r = sun.distance * _auKm;
    final i = math.atan2(r * math.sin(psi), dm - r * cosPsi);
    return (1 + math.cos(i)) / 2;
  }
}

enum MoonPhase { newMoon, firstQuarter, fullMoon, lastQuarter }

/// Phases of the Moon (Meeus ch. 49).
abstract final class MoonPhases {
  static const _quarter = {
    MoonPhase.newMoon: 0.0,
    MoonPhase.firstQuarter: 0.25,
    MoonPhase.fullMoon: 0.5,
    MoonPhase.lastQuarter: 0.75,
  };

  /// JDE (TD) of the phase with lunation index nearest the decimal [year].
  static double jde(double year, MoonPhase phase) =>
      jdeForK(_snap(year, _quarter[phase]!), phase);

  /// JDE of [phase] for the lunation number [k] (integer, or +0.25/0.5/0.75).
  static double jdeForK(double k, MoonPhase phase) {
    final t = k / 1236.85;
    final t2 = t * t, t3 = t2 * t, t4 = t3 * t;
    final jdeMean =
        2451550.09766 +
        29.530588861 * k +
        0.00015437 * t2 -
        0.00000015 * t3 +
        0.00000000073 * t4;
    final e = 1 - 0.002516 * t - 0.0000074 * t2;
    final m =
        (2.5534 + 29.1053567 * k - 0.0000014 * t2 - 0.00000011 * t3) * degToRad;
    final mp =
        (201.5643 +
            385.81693528 * k +
            0.0107582 * t2 +
            0.00001238 * t3 -
            0.000000058 * t4) *
        degToRad;
    final f =
        (160.7108 +
            390.67050284 * k -
            0.0016118 * t2 -
            0.00000227 * t3 +
            0.000000011 * t4) *
        degToRad;
    final om =
        (124.7746 - 1.56375588 * k + 0.0020672 * t2 + 0.00000215 * t3) *
        degToRad;
    final s = math.sin;
    final e2 = e * e;

    double corr;
    if (phase == MoonPhase.newMoon || phase == MoonPhase.fullMoon) {
      final nw = phase == MoonPhase.newMoon;
      corr =
          (nw ? -0.4072 : -0.40614) * s(mp) +
          (nw ? 0.17241 : 0.17302) * e * s(m) +
          (nw ? 0.01608 : 0.01614) * s(2 * mp) +
          (nw ? 0.01039 : 0.01043) * s(2 * f) +
          (nw ? 0.00739 : 0.00734) * e * s(mp - m) +
          (nw ? -0.00514 : -0.00515) * e * s(mp + m) +
          (nw ? 0.00208 : 0.00209) * e2 * s(2 * m) -
          0.00111 * s(mp - 2 * f) -
          0.00057 * s(mp + 2 * f) +
          0.00056 * e * s(2 * mp + m) -
          0.00042 * s(3 * mp) +
          0.00042 * e * s(m + 2 * f) +
          0.00038 * e * s(m - 2 * f) -
          0.00024 * e * s(2 * mp - m) -
          0.00017 * s(om) -
          0.00007 * s(mp + 2 * m) +
          0.00004 * s(2 * mp - 2 * f) +
          0.00004 * s(3 * m) +
          0.00003 * s(mp + m - 2 * f) +
          0.00003 * s(2 * mp + 2 * f) -
          0.00003 * s(mp + m + 2 * f) +
          0.00003 * s(mp - m + 2 * f) -
          0.00002 * s(mp - m - 2 * f) -
          0.00002 * s(3 * mp + m) +
          0.00002 * s(4 * mp);
    } else {
      corr =
          -0.62801 * s(mp) +
          0.17172 * e * s(m) -
          0.01183 * e * s(mp + m) +
          0.00862 * s(2 * mp) +
          0.00804 * s(2 * f) +
          0.00454 * e * s(mp - m) +
          0.00204 * e2 * s(2 * m) -
          0.0018 * s(mp - 2 * f) -
          0.0007 * s(mp + 2 * f) -
          0.0004 * s(3 * mp) -
          0.00034 * s(2 * mp - m) +
          0.00032 * e * s(m + 2 * f) +
          0.00032 * e * s(m - 2 * f) -
          0.00028 * e2 * s(mp + 2 * m) +
          0.00027 * e * s(2 * mp + m) -
          0.00017 * s(om) -
          0.00005 * s(mp - m - 2 * f) +
          0.00004 * s(2 * mp + 2 * f) -
          0.00004 * s(mp + m + 2 * f) +
          0.00004 * s(mp - 2 * m) +
          0.00003 * s(mp + m - 2 * f) +
          0.00003 * s(3 * m) +
          0.00002 * s(2 * mp - 2 * f) +
          0.00002 * s(mp - m + 2 * f) -
          0.00002 * s(3 * mp + m);
      final w =
          0.00306 -
          0.00038 * e * math.cos(m) +
          0.00026 * math.cos(mp) -
          0.00002 * (math.cos(mp - m) - math.cos(mp + m) - math.cos(2 * f));
      corr += phase == MoonPhase.firstQuarter ? w : -w;
    }

    final a = <double>[
      299.77 + 0.107408 * k - 0.009173 * t2,
      251.88 + 0.016321 * k,
      251.83 + 26.651886 * k,
      349.42 + 36.412478 * k,
      84.66 + 18.206239 * k,
      141.74 + 53.303771 * k,
      207.14 + 2.453732 * k,
      154.84 + 7.306860 * k,
      34.52 + 27.261239 * k,
      207.19 + 0.121824 * k,
      291.34 + 1.844379 * k,
      161.72 + 24.198154 * k,
      239.56 + 25.513099 * k,
      331.55 + 3.592518 * k,
    ];
    const ac = [
      0.000325,
      0.000165,
      0.000164,
      0.000126,
      0.00011,
      0.000062,
      0.00006,
      0.000056,
      0.000047,
      0.000042,
      0.00004,
      0.000037,
      0.000035,
      0.000023,
    ];
    var extra = 0.0;
    for (var i = 0; i < 14; i++) {
      extra += ac[i] * math.sin(a[i] * degToRad);
    }
    return jdeMean + corr + extra;
  }

  static double _snap(double year, double q) {
    final k = (year - 2000) * 12.3685;
    return (k - q + 0.5).floorToDouble() + q;
  }
}
