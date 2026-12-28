import 'dart:math' as math;

const double _arcsecPerRadian = 206265;

/// Optical formulas. Distances in mm, angles in degrees unless noted.
abstract final class OpticalMaths {
  static double hyperfocal(double focalLength, double fStop, double coc) =>
      (focalLength * focalLength) / (fStop * coc) + focalLength;

  static double nearLimit(
    double hyperfocal,
    double focalLength,
    double focusDistance,
  ) =>
      focusDistance *
      (hyperfocal - focalLength) /
      (hyperfocal + focusDistance - 2 * focalLength);

  /// Returns [double.infinity] when the focus distance is at or beyond the
  /// hyperfocal distance.
  static double farLimit(
    double hyperfocal,
    double focalLength,
    double focusDistance,
  ) {
    if (focusDistance >= hyperfocal) return double.infinity;
    return focusDistance *
        (hyperfocal - focalLength) /
        (hyperfocal - focusDistance);
  }

  /// Depth of field; [double.infinity] if the far limit is infinite, 0 for a
  /// non-positive focus distance.
  static double depthOfField(
    double focalLength,
    double fStop,
    double coc,
    double focusDistance,
  ) {
    if (focusDistance <= 0) return 0;
    final h = hyperfocal(focalLength, fStop, coc);
    final far = farLimit(h, focalLength, focusDistance);
    if (far.isInfinite) return double.infinity;
    return far - nearLimit(h, focalLength, focusDistance);
  }

  /// Exposure time (s) giving equal exposure when changing ISO and f-number.
  static double longExposureTime({
    required double meteringIso,
    required double meteringFStop,
    required double exposureTime,
    required double desiredIso,
    required double desiredFStop,
  }) {
    final isoStops = math.log(meteringIso / desiredIso) / math.ln2;
    final apertureStops = _stops(desiredFStop) - _stops(meteringFStop);
    return exposureTime * math.pow(2, isoStops + apertureStops);
  }

  static double _stops(double fNumber) => 2 * math.log(fNumber) / math.ln2;

  /// Field of view in degrees for one image dimension.
  static double fieldOfView(double focalLength, double imageSize) =>
      2 * math.atan(imageSize / (2 * focalLength)) * 180 / math.pi;

  static double fieldOfViewDiagonal(
    double focalLength,
    double sizeX,
    double sizeY,
  ) => fieldOfView(focalLength, math.sqrt(sizeX * sizeX + sizeY * sizeY));

  static double focalLengthForFov(double fovDegrees, double imageSize) =>
      imageSize / math.tan(fovDegrees * math.pi / 360) / 2;

  static double focalLengthForFovDiagonal(
    double fovDegrees,
    double sizeX,
    double sizeY,
  ) => focalLengthForFov(fovDegrees, math.sqrt(sizeX * sizeX + sizeY * sizeY));

  /// Legacy PhotoDroid minimum object distance, kept for result parity.
  static double minimumObjectDistance(
    double focalLength,
    double sensorSize,
    double objectSize,
  ) {
    final half = math.atan(sensorSize / (2 * focalLength));
    return objectSize / math.atan(2 * half);
  }

  /// Crop factor relative to a 36 mm wide sensor, rounded to 1 decimal.
  static double cropFactor(double sensorWidth) =>
      (36.0 / sensorWidth * 10).roundToDouble() / 10;

  static double equivalentFocalLength(double sensorWidth, double focalLength) =>
      focalLength * cropFactor(sensorWidth);

  /// Flash range (m) for guide number at ISO 100.
  static double flashDistance(double guideNumber, double fStop, double iso) =>
      guideNumber / fStop * math.sqrt(iso / 100);

  /// Aperture needed for a flash at [distance] metres.
  static double flashAperture(
    double guideNumber,
    double distance,
    double iso,
  ) => guideNumber / distance * math.sqrt(iso / 100);

  /// Image scale in arcseconds per pixel (pixelSize in µm).
  static double pixelResolution(double focalLength, double pixelSize) =>
      _arcsecPerRadian / focalLength * pixelSize;

  /// Approximate limiting magnitude (apertures/focal length in mm, time in s).
  static double limitingMagnitude(
    double aperture,
    double focalLength,
    double exposureTime,
    double iso,
  ) {
    final t = _log10(exposureTime / 60);
    return 8.4 +
        5 * _log10(aperture / 10) +
        2 * t -
        _log10(focalLength / 10) +
        2.5 * _log10(iso / 800);
  }

  static double _log10(double x) => math.log(x) / math.ln10;
}
