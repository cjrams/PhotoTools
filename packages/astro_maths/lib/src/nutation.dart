import 'dart:math' as math;

import 'angles.dart';
import 'julian.dart';
import 'nutation_table.dart';

/// Nutation and obliquity (Meeus ch. 22).
///
/// [arcsec] uses the full 63-term IAU 1980 series (Table 22.A);
/// [approxArcsec] is the book's short form (0.5″ in Δψ, 0.1″ in Δε).
abstract final class Nutation {
  /// (Δψ, Δε) in arcseconds.
  static ({double dPsi, double dEps}) arcsec(double jde) {
    final t = Julian.centuries(jde);
    double arg(List<double> c) =>
        (c[0] + c[1] * t + c[2] * t * t + c[3] * t * t * t) * degToRad;
    final d = arg([297.85036, 445267.11148, -0.0019142, 1 / 189474]);
    final m = arg([357.52772, 35999.050340, -0.0001603, -1 / 300000]);
    final n = arg([134.96298, 477198.867398, 0.0086972, 1 / 5620]);
    final f = arg([93.27191, 483202.017538, -0.0036825, 1 / 327270]);
    final om = arg([125.04452, -1934.136261, 0.0020708, 1 / 450000]);
    var dPsi = 0.0, dEps = 0.0;
    for (final r in nutationTable.reversed) {
      final a = r[0] * d + r[1] * m + r[2] * n + r[3] * f + r[4] * om;
      dPsi += math.sin(a) * (r[5] + r[6] * t);
      dEps += math.cos(a) * (r[7] + r[8] * t);
    }
    return (dPsi: dPsi * 1e-4, dEps: dEps * 1e-4);
  }

  /// Low-accuracy nutation (Meeus ch. 22), (Δψ, Δε) in arcseconds.
  static ({double dPsi, double dEps}) approxArcsec(double jde) {
    final t = Julian.centuries(jde);
    final omega = 125.04452 - 1934.136261 * t;
    final l = 280.4665 + 36000.7698 * t;
    final lp = 218.3165 + 481267.8813 * t;
    return (
      dPsi:
          -17.20 * sinD(omega) -
          1.32 * sinD(2 * l) -
          0.23 * sinD(2 * lp) +
          0.21 * sinD(2 * omega),
      dEps:
          9.20 * cosD(omega) +
          0.57 * cosD(2 * l) +
          0.10 * cosD(2 * lp) -
          0.09 * cosD(2 * omega),
    );
  }

  /// Mean obliquity of the ecliptic in degrees (Laskar, Meeus eq. 22.3).
  static double meanObliquity(double jde) {
    final u = Julian.centuries(jde) / 100;
    const c = [
      -4680.93,
      -1.55,
      1999.25,
      -51.38,
      -249.67,
      -39.05,
      7.12,
      27.87,
      5.79,
      2.45,
    ];
    var s = 0.0;
    for (var i = c.length - 1; i >= 0; i--) {
      s = s * u + c[i];
    }
    return 23 + 26 / 60 + (21.448 + s * u) / 3600;
  }

  /// True obliquity in degrees (mean + Δε).
  static double trueObliquity(double jde) =>
      meanObliquity(jde) + arcsec(jde).dEps / 3600;
}
