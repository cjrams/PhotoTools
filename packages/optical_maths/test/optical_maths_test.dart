import 'package:optical_maths/optical_maths.dart';
import 'package:test/test.dart';

// Expected values come from the legacy PhotoDroid C++ unit tests.
void main() {
  const f = 1000.0, n = 4.0, coc = 0.019, d = 9000.0;
  final h = OpticalMaths.hyperfocal(f, n, coc);

  test('hyperfocal', () => expect(h, closeTo(13158894.73684, 1e-4)));
  test('near/far limits', () {
    expect(OpticalMaths.nearLimit(h, f, d), closeTo(8994.53132, 1e-4));
    expect(OpticalMaths.farLimit(h, f, d), closeTo(9005.47532, 1e-4));
  });
  test('depth of field', () {
    expect(OpticalMaths.depthOfField(f, n, coc, d), closeTo(10.944, 1e-3));
    expect(OpticalMaths.depthOfField(f, n, coc, h), double.infinity);
    expect(OpticalMaths.depthOfField(f, n, coc, 0), 0);
  });
  test('long exposure', () {
    expect(
      OpticalMaths.longExposureTime(
        meteringIso: 800,
        meteringFStop: 4,
        exposureTime: 600,
        desiredIso: 800,
        desiredFStop: 8,
      ),
      closeTo(2400, 1e-6),
    );
    expect(
      OpticalMaths.longExposureTime(
        meteringIso: 800,
        meteringFStop: 4,
        exposureTime: 600,
        desiredIso: 1600,
        desiredFStop: 4,
      ),
      closeTo(300, 1e-6),
    );
  });
  test('crop factor / equivalent focal length', () {
    expect(OpticalMaths.cropFactor(22.2), 1.6);
    expect(OpticalMaths.equivalentFocalLength(22.2, 1000), closeTo(1600, 1e-9));
  });
  test('flash', () {
    expect(OpticalMaths.flashDistance(58, 4, 800), closeTo(41.01219, 1e-4));
    expect(OpticalMaths.flashAperture(58, 9, 800), closeTo(18.22764, 1e-4));
  });
  test('minimum object distance (legacy parity)', () {
    expect(
      OpticalMaths.minimumObjectDistance(1000, 14.8, 1800),
      closeTo(121632.7209, 1e-3),
    );
    expect(
      OpticalMaths.minimumObjectDistance(50, 14.8, 1800),
      closeTo(6297.65829, 1e-3),
    );
    expect(
      OpticalMaths.minimumObjectDistance(10, 14.8, 1800),
      closeTo(1988.14576, 1e-3),
    );
  });
  test('field of view round trip', () {
    final fov = OpticalMaths.fieldOfView(50, 36);
    expect(fov, closeTo(39.5978, 1e-3));
    expect(OpticalMaths.focalLengthForFov(fov, 36), closeTo(50, 1e-9));
    expect(OpticalMaths.fieldOfViewDiagonal(50, 36, 24), closeTo(46.8, 0.05));
  });
  test('stops', () {
    expect(OpticalParams.fNumber(1), closeTo(1.414, 1e-3));
    expect(OpticalParams.stop(OpticalParams.fNumber(5)), closeTo(5, 1e-12));
  });
  test('pixel resolution / limiting magnitude', () {
    expect(OpticalMaths.pixelResolution(1000, 5), closeTo(1031.325, 1e-3));
    expect(
      OpticalMaths.limitingMagnitude(100, 1000, 60, 800),
      closeTo(8.4 + 5 - 2, 1e-9),
    );
  });
}
