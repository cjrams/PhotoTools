import 'angles.dart';
import 'julian.dart';

/// Nutation and obliquity (Meeus ch. 22).
///
/// Uses the low-accuracy expressions given in the book (about 0.5″ in Δψ and
/// 0.1″ in Δε). The full 63-term IAU 1980 series can replace [_nutation]
/// without changing callers.
abstract final class Nutation {
  /// (Δψ, Δε) in arcseconds.
  static ({double dPsi, double dEps}) arcsec(double jde) {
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
