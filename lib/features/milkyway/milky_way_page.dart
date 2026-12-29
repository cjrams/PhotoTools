import 'package:astro_maths/astro_maths.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/settings.dart';
import '../../widgets/labeled_slider.dart';
import '../../widgets/location_button.dart';

String _ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _hm(DateTime t) {
  final l = t.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

class MilkyWayPage extends StatefulWidget {
  const MilkyWayPage({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  State<MilkyWayPage> createState() => _MilkyWayPageState();
}

class _MilkyWayPageState extends State<MilkyWayPage> {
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

  @override
  Widget build(BuildContext context) {
    final window = MilkyWayVisibility.bestWindow(
      dayUtc: DateTime.utc(date.year, date.month, date.day),
      latitude: double.tryParse(lat.text) ?? 0,
      longitude: double.tryParse(lon.text) ?? 0,
    );

    String verdict;
    IconData icon;
    if (window == null) {
      verdict = 'The Milky Way core is not visible in a dark sky this night.';
      icon = Icons.cloud_off;
    } else if (window.isMoonFriendly) {
      verdict = 'Good night for the Milky Way core: dark sky, little Moon.';
      icon = Icons.check_circle;
    } else {
      verdict =
          'The Moon is up and bright during the window; contrast will suffer.';
      icon = Icons.warning_amber;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Milky Way visibility')),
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
            subtitle: const Text('Night starting this evening'),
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
          Card.filled(
            child: ListTile(
              leading: Icon(icon),
              title: Text(verdict, key: const Key('verdict')),
            ),
          ),
          if (window != null)
            ResultCard(
              rows: {
                'Window': '${_hm(window.start)} – ${_hm(window.end)}',
                'Duration':
                    '${window.duration.inHours} h ${window.duration.inMinutes % 60} min',
                'Peak core altitude':
                    '${window.peakAltitude.toStringAsFixed(0)}°',
                'Moon illuminated':
                    '${(window.moonIlluminatedFraction * 100).toStringAsFixed(0)} %',
                'Moon up during window':
                    '${(window.moonUpFraction * 100).toStringAsFixed(0)} %',
              },
            ),
          const SizedBox(height: 8),
          Text(
            'Next good nights from today',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final n in MilkyWayVisibility.nextNights(
            fromUtc: DateTime.now().toUtc(),
            latitude: double.tryParse(lat.text) ?? 0,
            longitude: double.tryParse(lon.text) ?? 0,
          ))
            ListTile(
              key: const Key('next-night'),
              dense: true,
              title: Text(_ymd(n.key)),
              subtitle: Text(
                '${_hm(n.value.start)} – ${_hm(n.value.end)}, '
                'peak ${n.value.peakAltitude.toStringAsFixed(0)}°, '
                'Moon ${(n.value.moonIlluminatedFraction * 100).toStringAsFixed(0)} %',
              ),
              onTap: () => setState(() => date = n.key),
            ),
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Window = astronomical night (Sun below −18°) with the Galactic '
              'Centre above 10°. Times in the device time zone.',
            ),
          ),
        ],
      ),
    );
  }
}
