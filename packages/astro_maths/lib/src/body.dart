import 'coordinates.dart';

/// A celestial body with an apparent geocentric position.
///
/// Implemented by `Sun` and (soon) `Moon`; planets can be added later without
/// changing rise/transit/set or visibility code.
abstract interface class CelestialBody {
  /// Apparent equatorial position for Julian Ephemeris Day [jde] (TD).
  Equatorial position(double jde);

  /// Standard altitude h0 (deg) of the geometric centre at rise/set for this
  /// body, given its position; see Meeus ch. 15.
  double standardAltitude(Equatorial position);
}
