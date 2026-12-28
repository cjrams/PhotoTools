import 'package:material_ui/material_ui.dart';
import 'package:optical_maths/optical_maths.dart';

import '../../widgets/labeled_slider.dart';
import '../gear/gear_page.dart';

const _stops = [1.4, 2.0, 2.8, 4.0, 5.6, 8.0, 11.0, 16.0, 22.0];
const _isos = [100.0, 200.0, 400.0, 800.0, 1600.0, 3200.0, 6400.0];

String fmtTime(double s) {
  if (s < 1) return '1/${(1 / s).round()} s';
  if (s < 60) return '${s.toStringAsFixed(1)} s';
  final m = s ~/ 60;
  final r = (s - m * 60).round();
  return m >= 60 ? '${m ~/ 60} h ${m % 60} min' : '$m min $r s';
}

/// Field of view for a sensor/focal length combination.
class FieldOfViewPage extends StatefulWidget {
  const FieldOfViewPage({super.key});
  @override
  State<FieldOfViewPage> createState() => _FovState();
}

class _FovState extends State<FieldOfViewPage> {
  double focal = 50, w = 36, h = 24;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Field of view')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PickCameraButton(
          onPicked: (c) => setState(() {
            w = c.widthMm;
            h = c.heightMm;
          }),
        ),
        LabeledSlider(
          label: 'Focal length (mm)',
          value: focal,
          min: 8,
          max: 2000,
          display: focal.round().toString(),
          onChanged: (v) => setState(() => focal = v),
        ),
        LabeledSlider(
          label: 'Sensor width (mm)',
          value: w,
          min: 4,
          max: 54,
          onChanged: (v) => setState(() => w = v),
        ),
        LabeledSlider(
          label: 'Sensor height (mm)',
          value: h,
          min: 3,
          max: 40,
          onChanged: (v) => setState(() => h = v),
        ),
        ResultCard(
          rows: {
            'Horizontal':
                '${OpticalMaths.fieldOfView(focal, w).toStringAsFixed(2)}°',
            'Vertical':
                '${OpticalMaths.fieldOfView(focal, h).toStringAsFixed(2)}°',
            'Diagonal':
                '${OpticalMaths.fieldOfViewDiagonal(focal, w, h).toStringAsFixed(2)}°',
            'Crop factor': OpticalMaths.cropFactor(w).toString(),
            '35 mm equivalent':
                '${OpticalMaths.equivalentFocalLength(w, focal).toStringAsFixed(0)} mm',
          },
        ),
      ],
    ),
  );
}

/// Exposure equivalence between ISO / aperture settings.
class LongExposurePage extends StatefulWidget {
  const LongExposurePage({super.key});
  @override
  State<LongExposurePage> createState() => _LongExposureState();
}

class _LongExposureState extends State<LongExposurePage> {
  int iso = 3, stop = 3, dIso = 3, dStop = 5;
  double seconds = 30;

  @override
  Widget build(BuildContext context) {
    final t = OpticalMaths.longExposureTime(
      meteringIso: _isos[iso],
      meteringFStop: _stops[stop],
      exposureTime: seconds,
      desiredIso: _isos[dIso],
      desiredFStop: _stops[dStop],
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Exposure equivalence')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LabeledSlider(
            label: 'Metered time (s)',
            value: seconds,
            min: 1,
            max: 600,
            display: seconds.round().toString(),
            onChanged: (v) => setState(() => seconds = v),
          ),
          LabeledSlider(
            label: 'Metered ISO',
            value: iso.toDouble(),
            min: 0,
            max: _isos.length - 1.0,
            divisions: _isos.length - 1,
            display: '${_isos[iso].round()}',
            onChanged: (v) => setState(() => iso = v.round()),
          ),
          LabeledSlider(
            label: 'Metered aperture f/',
            value: stop.toDouble(),
            min: 0,
            max: _stops.length - 1.0,
            divisions: _stops.length - 1,
            display: '${_stops[stop]}',
            onChanged: (v) => setState(() => stop = v.round()),
          ),
          LabeledSlider(
            label: 'Desired ISO',
            value: dIso.toDouble(),
            min: 0,
            max: _isos.length - 1.0,
            divisions: _isos.length - 1,
            display: '${_isos[dIso].round()}',
            onChanged: (v) => setState(() => dIso = v.round()),
          ),
          LabeledSlider(
            label: 'Desired aperture f/',
            value: dStop.toDouble(),
            min: 0,
            max: _stops.length - 1.0,
            divisions: _stops.length - 1,
            display: '${_stops[dStop]}',
            onChanged: (v) => setState(() => dStop = v.round()),
          ),
          ResultCard(rows: {'Exposure time': fmtTime(t)}),
        ],
      ),
    );
  }
}

/// Image scale (arcsec/pixel) and field per pixel for astrophotography.
class PixelResolutionPage extends StatefulWidget {
  const PixelResolutionPage({super.key});
  @override
  State<PixelResolutionPage> createState() => _PixelState();
}

class _PixelState extends State<PixelResolutionPage> {
  double focal = 600, pixel = 4.3;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pixel resolution')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PickCameraButton(
          onPicked: (c) => setState(() => pixel = c.pixelPitchUm),
        ),
        LabeledSlider(
          label: 'Focal length (mm)',
          value: focal,
          min: 50,
          max: 4000,
          display: focal.round().toString(),
          onChanged: (v) => setState(() => focal = v),
        ),
        LabeledSlider(
          label: 'Pixel size (µm)',
          value: pixel,
          min: 1,
          max: 12,
          display: pixel.toStringAsFixed(2),
          onChanged: (v) => setState(() => pixel = v),
        ),
        ResultCard(
          rows: {
            'Image scale':
                '${OpticalMaths.pixelResolution(focal, pixel).toStringAsFixed(2)} ″/px',
          },
        ),
      ],
    ),
  );
}

/// Limiting magnitude for an astro exposure.
class LimitingMagnitudePage extends StatefulWidget {
  const LimitingMagnitudePage({super.key});
  @override
  State<LimitingMagnitudePage> createState() => _LimitingState();
}

class _LimitingState extends State<LimitingMagnitudePage> {
  double aperture = 100, focal = 600, seconds = 120;
  int iso = 3;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Limiting magnitude')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LabeledSlider(
          label: 'Aperture (mm)',
          value: aperture,
          min: 30,
          max: 500,
          display: aperture.round().toString(),
          onChanged: (v) => setState(() => aperture = v),
        ),
        LabeledSlider(
          label: 'Focal length (mm)',
          value: focal,
          min: 100,
          max: 4000,
          display: focal.round().toString(),
          onChanged: (v) => setState(() => focal = v),
        ),
        LabeledSlider(
          label: 'Exposure (s)',
          value: seconds,
          min: 5,
          max: 1800,
          display: seconds.round().toString(),
          onChanged: (v) => setState(() => seconds = v),
        ),
        LabeledSlider(
          label: 'ISO',
          value: iso.toDouble(),
          min: 0,
          max: _isos.length - 1.0,
          divisions: _isos.length - 1,
          display: '${_isos[iso].round()}',
          onChanged: (v) => setState(() => iso = v.round()),
        ),
        ResultCard(
          rows: {
            'Limiting magnitude': OpticalMaths.limitingMagnitude(
              aperture,
              focal,
              seconds,
              _isos[iso],
            ).toStringAsFixed(1),
          },
        ),
      ],
    ),
  );
}

/// Distance needed to frame an object of a given size.
class MinimumDistancePage extends StatefulWidget {
  const MinimumDistancePage({super.key});
  @override
  State<MinimumDistancePage> createState() => _MinDistState();
}

class _MinDistState extends State<MinimumDistancePage> {
  double focal = 50, sensor = 24, object = 1800;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Minimum distance')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LabeledSlider(
          label: 'Focal length (mm)',
          value: focal,
          min: 8,
          max: 1000,
          display: focal.round().toString(),
          onChanged: (v) => setState(() => focal = v),
        ),
        LabeledSlider(
          label: 'Sensor size (mm)',
          value: sensor,
          min: 3,
          max: 40,
          onChanged: (v) => setState(() => sensor = v),
        ),
        LabeledSlider(
          label: 'Object size (mm)',
          value: object,
          min: 10,
          max: 20000,
          display: object.round().toString(),
          onChanged: (v) => setState(() => object = v),
        ),
        ResultCard(
          rows: {
            'Distance':
                '${(OpticalMaths.minimumObjectDistance(focal, sensor, object) / 1000).toStringAsFixed(2)} m',
          },
        ),
      ],
    ),
  );
}
