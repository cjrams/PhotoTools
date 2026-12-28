import 'dart:math' as math;

double _log2(double x) => math.log(x) / math.ln2;

/// Exposure, ND filter, star-trail and timelapse formulas.
abstract final class ExposureMaths {
  /// Exposure value normalised to ISO 100: EV100 = log2(N²/t) − log2(ISO/100).
  static double ev100(double fNumber, double shutterSeconds, double iso) =>
      _log2(fNumber * fNumber / shutterSeconds) - _log2(iso / 100);

  /// Shutter time (s) that gives [ev100] at the given aperture and ISO.
  static double shutterForEv(double ev100, double fNumber, double iso) =>
      fNumber * fNumber / (math.pow(2, ev100 + _log2(iso / 100)));

  /// Light reduction factor (e.g. 1000 for ND3.0) of an ND filter of [stops].
  static double ndFactor(double stops) => math.pow(2, stops).toDouble();

  /// Stops removed by a filter factor.
  static double ndStops(double factor) => _log2(factor);

  /// Optical density of a filter of [stops] (ND 3.0 ≈ 10 stops).
  static double ndDensity(double stops) => stops * math.log(2) / math.ln10;

  /// Exposure time with an ND filter in front of the lens.
  static double ndExposure(double seconds, double stops) =>
      seconds * ndFactor(stops);

  /// "500 rule": longest star-point exposure in seconds. [focalLength] is the
  /// real focal length, [cropFactor] relative to 36 mm. [rule] defaults to 500.
  static double ruleOf500(
    double focalLength,
    double cropFactor, {
    double rule = 500,
  }) => rule / (focalLength * cropFactor);

  /// NPF rule (F. Michaud): (35·N + 30·p) / f, p = pixel pitch in µm. Divide
  /// by cos(declination) to account for stars away from the celestial equator.
  static double npf(
    double fNumber,
    double pixelPitchUm,
    double focalLength, {
    double declinationDeg = 0,
  }) {
    final base = (35 * fNumber + 30 * pixelPitchUm) / focalLength;
    return base / math.cos(declinationDeg * math.pi / 180);
  }

  /// Number of frames needed to cover [eventSeconds] at [intervalSeconds].
  static int timelapseFrames(double eventSeconds, double intervalSeconds) =>
      (eventSeconds / intervalSeconds).ceil();

  /// Playback length in seconds of [frames] at [fps].
  static double timelapseClipSeconds(int frames, double fps) => frames / fps;
}
