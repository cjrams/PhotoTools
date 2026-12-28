import 'package:material_ui/material_ui.dart';
import 'package:optical_maths/optical_maths.dart';

class DofPage extends StatefulWidget {
  const DofPage({super.key});

  @override
  State<DofPage> createState() => _DofPageState();
}

class _DofPageState extends State<DofPage> {
  // Full-frame circle of confusion.
  static const _coc = 0.029;
  static const _stops = [1.4, 2.0, 2.8, 4.0, 5.6, 8.0, 11.0, 16.0, 22.0];

  double _focal = 50;
  int _stopIndex = 3;
  double _distanceM = 3;

  String _fmt(double mm) {
    if (mm.isInfinite) return '∞';
    return mm >= 1000
        ? '${(mm / 1000).toStringAsFixed(2)} m'
        : '${mm.toStringAsFixed(0)} mm';
  }

  @override
  Widget build(BuildContext context) {
    final fStop = _stops[_stopIndex];
    final s = _distanceM * 1000;
    final h = OpticalMaths.hyperfocal(_focal, fStop, _coc);
    final near = OpticalMaths.nearLimit(h, _focal, s);
    final far = OpticalMaths.farLimit(h, _focal, s);
    final dof = OpticalMaths.depthOfField(_focal, fStop, _coc, s);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Hyperfocal & DoF')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Focal length: ${_focal.round()} mm'),
          Slider(
            key: const Key('focal'),
            value: _focal,
            min: 8,
            max: 600,
            onChanged: (v) => setState(() => _focal = v),
          ),
          Text('Aperture: f/${fStop.toString()}'),
          Slider(
            key: const Key('aperture'),
            value: _stopIndex.toDouble(),
            min: 0,
            max: _stops.length - 1.0,
            divisions: _stops.length - 1,
            onChanged: (v) => setState(() => _stopIndex = v.round()),
          ),
          Text('Focus distance: ${_distanceM.toStringAsFixed(1)} m'),
          Slider(
            key: const Key('distance'),
            value: _distanceM,
            min: 0.3,
            max: 50,
            onChanged: (v) => setState(() => _distanceM = v),
          ),
          const SizedBox(height: 16),
          Card.filled(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Hyperfocal', _fmt(h), text),
                  _row('Near limit', _fmt(near), text),
                  _row('Far limit', _fmt(far), text),
                  _row('Depth of field', _fmt(dof), text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, TextTheme text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: text.bodyLarge),
        Text(value, key: Key(label), style: text.titleMedium),
      ],
    ),
  );
}
