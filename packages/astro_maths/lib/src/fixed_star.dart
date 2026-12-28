import 'body.dart';
import 'coordinates.dart';

/// A star or deep-sky position given at J2000.0, precessed to the date.
/// Also usable for the Galactic Centre; planets will implement
/// [CelestialBody] separately.
class FixedStar implements CelestialBody {
  const FixedStar(this.ra2000, this.dec2000);

  /// Sagittarius A*, the Galactic Centre (J2000: 17h45m40s, −29°00′28″).
  static const galacticCentre = FixedStar(266.41683, -29.00778);

  final double ra2000;
  final double dec2000;

  @override
  Equatorial position(double jde) =>
      Coordinates.precessFromJ2000(Equatorial(ra2000, dec2000), jde);

  @override
  double standardAltitude(Equatorial position) => -0.5667;
}
