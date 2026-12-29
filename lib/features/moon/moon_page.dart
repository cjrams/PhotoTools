import 'package:astro_maths/astro_maths.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/settings.dart';
import '../../widgets/labeled_slider.dart';
import '../../widgets/location_button.dart';

String _t(DateTime? t) {
  if (t == null) return '—';
  final l = t.toLocal();
  return '${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')} '
      '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

class MoonPage extends StatefulWidget {
  const MoonPage({super.key, this.initialDate});
  final DateTime? initialDate;
  @override
  State<MoonPage> createState() => _MoonPageState();
}

class _MoonPageState extends State<MoonPage> {
  late DateTime date = widget.initialDate ?? DateTime.now();
  late final TextEditingController lat;
  late final TextEditingController lon;

  @override
  void initState() {
    super.initState();
    final settings = SettingsScope.maybeOf(context);
    lat = TextEditingController(
      text: '${settings?.latitude ?? AppSettings.defaultLatitude}',
    );
    lon = TextEditingController(
      text: '${settings?.longitude ?? AppSettings.defaultLongitude}',
    );
  }

  void _saveLocation() {
    final la = double.tryParse(lat.text);
    final lo = double.tryParse(lon.text);
    if (la != null && lo != null) {
      SettingsScope.maybeOf(context)?.setLocation(la, lo);
    }
  }

  DateTime _phase(MoonPhase p, DateTime from) {
    final year =
        from.year + (from.difference(DateTime(from.year)).inDays) / 365.25;
    var jde = MoonPhases.jde(year, p);
    // Step forward until the event is not before the requested date.
    while (Julian.toDateTime(jde - Julian.deltaTForJd(jde) / 86400)
        .isBefore(from.toUtc())) {
      jde += 29.530588861;
    }
    return Julian.toDateTime(jde - Julian.deltaTForJd(jde) / 86400);
  }

  @override
  Widget build(BuildContext context) {
    final utcDay = DateTime.utc(date.year, date.month, date.day);
    final jdUt = Julian.fromDateTime(
      DateTime.utc(date.year, date.month, date.day, 12),
    );
    final jde = Julian.toJde(jdUt);
    final moon = const Moon();
    final events = RiseTransitSetCalculator.compute(
      moon,
      dayUtc: utcDay,
      latitude: double.tryParse(lat.text) ?? 0,
      longitude: double.tryParse(lon.text) ?? 0,
    );
    final fraction = moon.illuminatedFraction(jde);
    final from = DateTime.utc(date.year, date.month, date.day);

    return Scaffold(
      appBar: AppBar(title: const Text('Moon')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: lat,
                  decoration: const InputDecoration(labelText: 'Latitude °N'),
                  onChanged: (_) {
                    setState(() {});
                    _saveLocation();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: lon,
                  decoration: const InputDecoration(labelText: 'Longitude °E'),
                  onChanged: (_) {
                    setState(() {});
                    _saveLocation();
                  },
                ),
              ),
              LocationButton(
                onLocated: (a, o) {
                  setState(() {
                    lat.text = a.toStringAsFixed(4);
                    lon.text = o.toStringAsFixed(4);
                  });
                  _saveLocation();
                },
              ),
            ],
          ),
          ListTile(
            title: Text(
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: date,
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              );
              if (d != null) setState(() => date = d);
            },
          ),
          ResultCard(
            rows: {
              'Illuminated': '${(fraction * 100).toStringAsFixed(0)} %',
              'Moonrise': _t(events.rise),
              'Moon transit': _t(events.transit),
              'Moonset': _t(events.set),
            },
          ),
          ResultCard(
            rows: {
              'Next new moon': _t(_phase(MoonPhase.newMoon, from)),
              'Next first quarter': _t(_phase(MoonPhase.firstQuarter, from)),
              'Next full moon': _t(_phase(MoonPhase.fullMoon, from)),
              'Next last quarter': _t(_phase(MoonPhase.lastQuarter, from)),
            },
          ),
          const Text('Times shown in the device time zone.'),
        ],
      ),
    );
  }
}
