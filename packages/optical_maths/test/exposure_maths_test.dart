import 'package:optical_maths/optical_maths.dart';
import 'package:test/test.dart';

void main() {
  test('EV100', () {
    expect(
      ExposureMaths.ev100(16, 1 / 100, 100),
      closeTo(14.64, 0.01),
    ); // sunny 16
    expect(ExposureMaths.ev100(1.0, 1, 100), 0);
    expect(ExposureMaths.ev100(8, 1, 400), closeTo(4, 1e-9));
  });
  test('shutterForEv inverts ev100', () {
    final ev = ExposureMaths.ev100(2.8, 1 / 60, 800);
    expect(ExposureMaths.shutterForEv(ev, 2.8, 800), closeTo(1 / 60, 1e-12));
  });
  test('ND filters', () {
    expect(ExposureMaths.ndFactor(10), 1024);
    expect(ExposureMaths.ndStops(1000), closeTo(9.966, 1e-3));
    expect(ExposureMaths.ndDensity(10), closeTo(3.01, 0.01));
    expect(ExposureMaths.ndExposure(1 / 125, 10), closeTo(8.192, 1e-9));
  });
  test('500 rule and NPF', () {
    expect(ExposureMaths.ruleOf500(24, 1.5), closeTo(13.89, 0.01));
    // 14 mm f/2.8, 5.9 µm pixels: (98 + 177) / 14
    expect(ExposureMaths.npf(2.8, 5.9, 14), closeTo(19.64, 0.01));
    expect(
      ExposureMaths.npf(2.8, 5.9, 14, declinationDeg: 60),
      closeTo(39.29, 0.01),
    );
  });
  test('timelapse', () {
    final frames = ExposureMaths.timelapseFrames(2 * 3600, 5);
    expect(frames, 1440);
    expect(ExposureMaths.timelapseClipSeconds(frames, 24), 60);
  });
}
