import 'package:material_ui/material_ui.dart';
import 'package:optical_maths/optical_maths.dart';

import '../../widgets/labeled_slider.dart';
import '../gear/gear_page.dart';
import 'calculators.dart' show fmtTime;

const _fStops = [1.4, 1.8, 2.0, 2.8, 4.0, 5.6, 8.0, 11.0, 16.0, 22.0];
const _isoList = [100.0, 200.0, 400.0, 800.0, 1600.0, 3200.0, 6400.0, 12800.0];

class EvPage extends StatefulWidget {
  const EvPage({super.key});
  @override
  State<EvPage> createState() => _EvState();
}

class _EvState extends State<EvPage> {
  int stop = 8, iso = 0;
  double log2Shutter = -7; // 1/128 s

  @override
  Widget build(BuildContext context) {
    final t = _pow2(log2Shutter.round());
    final ev = ExposureMaths.ev100(_fStops[stop], t, _isoList[iso]);
    return Scaffold(
      appBar: AppBar(title: const Text('Exposure value')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LabeledSlider(
            label: 'Aperture f/',
            value: stop.toDouble(),
            min: 0,
            max: _fStops.length - 1.0,
            divisions: _fStops.length - 1,
            display: '${_fStops[stop]}',
            onChanged: (v) => setState(() => stop = v.round()),
          ),
          LabeledSlider(
            label: 'Shutter',
            value: log2Shutter,
            min: -13,
            max: 6,
            divisions: 19,
            display: fmtTime(t),
            onChanged: (v) => setState(() => log2Shutter = v),
          ),
          LabeledSlider(
            label: 'ISO',
            value: iso.toDouble(),
            min: 0,
            max: _isoList.length - 1.0,
            divisions: _isoList.length - 1,
            display: '${_isoList[iso].round()}',
            onChanged: (v) => setState(() => iso = v.round()),
          ),
          ResultCard(
            rows: {
              'EV (ISO 100)': ev.toStringAsFixed(1),
              'EV at selected ISO': (ev + _log2(_isoList[iso] / 100))
                  .toStringAsFixed(1),
            },
          ),
        ],
      ),
    );
  }
}

double _pow2(int n) => n >= 0 ? (1 << n).toDouble() : 1 / (1 << -n);
double _log2(double x) => ExposureMaths.ndStops(x);

class NdFilterPage extends StatefulWidget {
  const NdFilterPage({super.key});
  @override
  State<NdFilterPage> createState() => _NdState();
}

class _NdState extends State<NdFilterPage> {
  double stops = 6;
  double log2Shutter = -6; // 1/64 s

  @override
  Widget build(BuildContext context) {
    final t = _pow2(log2Shutter.round());
    return Scaffold(
      appBar: AppBar(title: const Text('ND filter')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LabeledSlider(
            label: 'Filter stops',
            value: stops,
            min: 1,
            max: 20,
            divisions: 19,
            display: stops.round().toString(),
            onChanged: (v) => setState(() => stops = v),
          ),
          LabeledSlider(
            label: 'Metered shutter',
            value: log2Shutter,
            min: -13,
            max: 4,
            divisions: 17,
            display: fmtTime(t),
            onChanged: (v) => setState(() => log2Shutter = v),
          ),
          ResultCard(
            rows: {
              'Factor':
                  'ND${ExposureMaths.ndFactor(stops.roundToDouble()).round()}',
              'Density': ExposureMaths.ndDensity(stops.roundToDouble())
                  .toStringAsFixed(1),
              'Exposure with filter': fmtTime(
                ExposureMaths.ndExposure(t, stops.roundToDouble()),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class StarTrailPage extends StatefulWidget {
  const StarTrailPage({super.key});
  @override
  State<StarTrailPage> createState() => _StarTrailState();
}

class _StarTrailState extends State<StarTrailPage> {
  double focal = 24, crop = 1.5, aperture = 2.8, pixel = 4.0, dec = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Star trails (500 / NPF)')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PickCameraButton(
          onPicked: (c) => setState(() {
            crop = c.cropFactor.clamp(1.0, 3.0);
            pixel = c.pixelPitchUm.clamp(1.0, 9.0);
          }),
        ),
        LabeledSlider(
          label: 'Focal length (mm)',
          value: focal,
          min: 8,
          max: 200,
          display: focal.round().toString(),
          onChanged: (v) => setState(() => focal = v),
        ),
        LabeledSlider(
          label: 'Crop factor',
          value: crop,
          min: 1,
          max: 3,
          display: crop.toStringAsFixed(1),
          onChanged: (v) => setState(() => crop = v),
        ),
        LabeledSlider(
          label: 'Aperture f/',
          value: aperture,
          min: 1.2,
          max: 8,
          onChanged: (v) => setState(() => aperture = v),
        ),
        LabeledSlider(
          label: 'Pixel pitch (µm)',
          value: pixel,
          min: 1,
          max: 9,
          onChanged: (v) => setState(() => pixel = v),
        ),
        LabeledSlider(
          label: 'Declination (°)',
          value: dec,
          min: 0,
          max: 80,
          display: dec.round().toString(),
          onChanged: (v) => setState(() => dec = v),
        ),
        ResultCard(
          rows: {
            '500 rule': fmtTime(ExposureMaths.ruleOf500(focal, crop)),
            'NPF rule': fmtTime(
              ExposureMaths.npf(aperture, pixel, focal, declinationDeg: dec),
            ),
          },
        ),
      ],
    ),
  );
}

class TimelapsePage extends StatefulWidget {
  const TimelapsePage({super.key});
  @override
  State<TimelapsePage> createState() => _TimelapseState();
}

class _TimelapseState extends State<TimelapsePage> {
  double minutes = 120, interval = 5, fps = 24;

  @override
  Widget build(BuildContext context) {
    final frames = ExposureMaths.timelapseFrames(minutes * 60, interval);
    return Scaffold(
      appBar: AppBar(title: const Text('Timelapse')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LabeledSlider(
            label: 'Event duration (min)',
            value: minutes,
            min: 5,
            max: 720,
            display: minutes.round().toString(),
            onChanged: (v) => setState(() => minutes = v),
          ),
          LabeledSlider(
            label: 'Interval (s)',
            value: interval,
            min: 1,
            max: 60,
            display: interval.round().toString(),
            onChanged: (v) => setState(() => interval = v),
          ),
          LabeledSlider(
            label: 'Playback fps',
            value: fps,
            min: 12,
            max: 60,
            divisions: 4,
            display: fps.round().toString(),
            onChanged: (v) => setState(() => fps = v),
          ),
          ResultCard(
            rows: {
              'Frames': '$frames',
              'Clip length': fmtTime(
                ExposureMaths.timelapseClipSeconds(frames, fps),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class FlashPage extends StatefulWidget {
  const FlashPage({super.key});
  @override
  State<FlashPage> createState() => _FlashState();
}

class _FlashState extends State<FlashPage> {
  double gn = 40, distance = 5;
  int stop = 4, iso = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flash guide number')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LabeledSlider(
          label: 'Guide number (ISO 100, m)',
          value: gn,
          min: 10,
          max: 80,
          display: gn.round().toString(),
          onChanged: (v) => setState(() => gn = v),
        ),
        LabeledSlider(
          label: 'ISO',
          value: iso.toDouble(),
          min: 0,
          max: _isoList.length - 1.0,
          divisions: _isoList.length - 1,
          display: '${_isoList[iso].round()}',
          onChanged: (v) => setState(() => iso = v.round()),
        ),
        LabeledSlider(
          label: 'Aperture f/',
          value: stop.toDouble(),
          min: 0,
          max: _fStops.length - 1.0,
          divisions: _fStops.length - 1,
          display: '${_fStops[stop]}',
          onChanged: (v) => setState(() => stop = v.round()),
        ),
        LabeledSlider(
          label: 'Subject distance (m)',
          value: distance,
          min: 1,
          max: 30,
          onChanged: (v) => setState(() => distance = v),
        ),
        ResultCard(
          rows: {
            'Max range':
                '${OpticalMaths.flashDistance(gn, _fStops[stop], _isoList[iso]).toStringAsFixed(1)} m',
            'Aperture at distance':
                'f/${OpticalMaths.flashAperture(gn, distance, _isoList[iso]).toStringAsFixed(1)}',
          },
        ),
      ],
    ),
  );
}
