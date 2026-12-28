import 'angles.dart';
import 'julian.dart';
import 'nutation.dart';

/// Sidereal time at Greenwich (Meeus ch. 12), in degrees.
abstract final class Sidereal {
  /// Mean sidereal time at Greenwich for a UT Julian Day.
  static double meanGreenwich(double jdUt) {
    final t = (jdUt - Julian.j2000) / 36525;
    return normalize360(
      280.46061837 +
          360.98564736629 * (jdUt - Julian.j2000) +
          0.000387933 * t * t -
          t * t * t / 38710000,
    );
  }

  /// Apparent sidereal time at Greenwich (mean + Δψ cos ε).
  static double apparentGreenwich(double jdUt) {
    final jde = Julian.toJde(jdUt);
    final dPsi = Nutation.arcsec(jde).dPsi / 3600;
    return normalize360(
      meanGreenwich(jdUt) + dPsi * cosD(Nutation.trueObliquity(jde)),
    );
  }
}
