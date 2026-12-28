import 'dart:math' as math;

/// Conversions between f-numbers and stops.
abstract final class OpticalParams {
  /// f-number for a stop value (0 → f/1, 1 → f/1.4, 2 → f/2 ...).
  static double fNumber(double stop) => math.pow(2, stop / 2).toDouble();

  /// Stop value for an f-number.
  static double stop(double fNumber) => 2 * math.log(fNumber) / math.ln2;
}
