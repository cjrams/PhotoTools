import 'dart:math' as math;

const double degToRad = math.pi / 180;
const double radToDeg = 180 / math.pi;

/// Reduces [degrees] to [0, 360).
double normalize360(double degrees) {
  final r = degrees % 360;
  return r < 0 ? r + 360 : r;
}

/// Reduces [degrees] to [-180, 180).
double normalize180(double degrees) {
  final r = normalize360(degrees);
  return r >= 180 ? r - 360 : r;
}

double sinD(double deg) => math.sin(deg * degToRad);
double cosD(double deg) => math.cos(deg * degToRad);
double tanD(double deg) => math.tan(deg * degToRad);
