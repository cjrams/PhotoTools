import 'package:astro_maths/astro_maths.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/settings.dart';
import '../../widgets/location_button.dart';

class SunPage extends StatefulWidget {
  const SunPage({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  State<SunPage> createState() => _SunPageState();
}

class _SunPageState extends State<SunPage> {
  late DateTime _date = widget.initialDate ?? DateTime.now();
  late final TextEditingController _lat;
  late final TextEditingController _lon;

  @override
  void initState() {
    super.initState();
    final settings = SettingsScope.maybeOf(context);
    _lat = TextEditingController(
      text: '${settings?.latitude ?? AppSettings.defaultLatitude}',
    );
    _lon = TextEditingController(
      text: '${settings?.longitude ?? AppSettings.defaultLongitude}',
    );
  }

  void _saveLocation() {
    final la = double.tryParse(_lat.text);
    final lo = double.tryParse(_lon.text);
    if (la != null && lo != null) {
      SettingsScope.maybeOf(context)?.setLocation(la, lo);
    }
  }

  RiseTransitSet _events(double? h0) => RiseTransitSetCalculator.compute(
    const Sun(),
    dayUtc: DateTime.utc(_date.year, _date.month, _date.day),
    latitude: double.tryParse(_lat.text) ?? 0,
    longitude: double.tryParse(_lon.text) ?? 0,
    h0: h0,
  );

  String _t(DateTime? t) {
    if (t == null) return '—';
    final l = t.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final sun = _events(null);
    final civil = _events(-6);
    final nautical = _events(-12);
    final astro = _events(-18);
    final golden = _events(6);

    Widget row(String label, String a, String b) => ListTile(
      dense: true,
      title: Text(label),
      trailing: Text(b.isEmpty ? a : '$a  –  $b'),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Sun times')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _lat,
                  decoration: const InputDecoration(labelText: 'Latitude °N'),
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                    decimal: true,
                  ),
                  onChanged: (_) {
                    setState(() {});
                    _saveLocation();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _lon,
                  decoration: const InputDecoration(labelText: 'Longitude °E'),
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                    decimal: true,
                  ),
                  onChanged: (_) {
                    setState(() {});
                    _saveLocation();
                  },
                ),
              ),
              LocationButton(
                onLocated: (a, o) {
                  setState(() {
                    _lat.text = a.toStringAsFixed(4);
                    _lon.text = o.toStringAsFixed(4);
                  });
                  _saveLocation();
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListTile(
            title: Text(
              '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              );
              if (d != null) setState(() => _date = d);
            },
          ),
          Card.filled(
            child: Column(
              children: [
                row('Astronomical twilight', _t(astro.rise), _t(astro.set)),
                row('Nautical twilight', _t(nautical.rise), _t(nautical.set)),
                row('Civil twilight', _t(civil.rise), _t(civil.set)),
                row('Sunrise – Sunset', _t(sun.rise), _t(sun.set)),
                row(
                  'Golden hour ends / starts',
                  _t(golden.rise),
                  _t(golden.set),
                ),
                row('Solar noon', _t(sun.transit), ''),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Times shown in the device time zone.'),
          ),
        ],
      ),
    );
  }
}
