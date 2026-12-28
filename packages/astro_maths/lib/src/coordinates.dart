import 'dart:math' as math;

import 'angles.dart';

/// Equatorial coordinates in degrees; [distance] in AU (0 if unknown).
class Equatorial {
  const Equatorial(this.ra, this.dec, [this.distance = 0]);
  final double ra;
  final double dec;
  final double distance;
}

/// Horizontal coordinates in degrees; azimuth measured from North through East.
class Horizontal {
  const Horizontal(this.azimuth, this.altitude);
  final double azimuth;
  final double altitude;
}

/// Coordinate transformations (Meeus ch. 13) and refraction (ch. 16).
abstract final class Coordinates {
  /// Ecliptic → equatorial for obliquity [eps].
  static Equatorial eclipticToEquatorial(double lon, double lat, double eps) {
    final ra = math.atan2(
      sinD(lon) * cosD(eps) - tanD(lat) * sinD(eps),
      cosD(lon),
    );
    final dec = math.asin(
      sinD(lat) * cosD(eps) + cosD(lat) * sinD(eps) * sinD(lon),
    );
    return Equatorial(normalize360(ra * radToDeg), dec * radToDeg);
  }

  /// Equatorial → horizontal. [lst] is local apparent sidereal time and
  /// [latitude] the observer latitude, both in degrees.
  static Horizontal equatorialToHorizontal(
    Equatorial eq,
    double lst,
    double latitude,
  ) {
    final h = lst - eq.ra;
    final az = math.atan2(
      sinD(h),
      cosD(h) * sinD(latitude) - tanD(eq.dec) * cosD(latitude),
    );
    final alt = math.asin(
      sinD(latitude) * sinD(eq.dec) + cosD(latitude) * cosD(eq.dec) * cosD(h),
    );
    // Meeus measures azimuth from South; convert to North-based.
    return Horizontal(normalize360(az * radToDeg + 180), alt * radToDeg);
  }

  /// Atmospheric refraction in degrees for true altitude [h] (Saemundsson,
  /// Meeus eq. 16.4) at 1010 hPa / 10 °C.
  static double refraction(double h) {
    final r = 1.02 / tanD(h + 10.3 / (h + 5.11)); // arcminutes
    return (r + 0.0019279) / 60;
  }
}
