import 'package:material_ui/material_ui.dart';

import '../calculators/calculators.dart';
import '../calculators/new_tools.dart';
import '../dof/dof_page.dart';
import '../gear/gear_page.dart';
import '../milkyway/milky_way_page.dart';
import '../moon/moon_page.dart';
import '../sun/sun_page.dart';

class _Tool {
  const _Tool(this.title, this.subtitle, this.icon, this.builder);
  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;
}

final _tools = <_Tool>[
  _Tool(
    'Hyperfocal & DoF',
    'Depth of field and focus limits',
    Icons.center_focus_strong,
    (_) => const DofPage(),
  ),
  _Tool(
    'Sun times',
    'Sunrise, noon, sunset and twilight',
    Icons.wb_twilight,
    (_) => const SunPage(),
  ),
  _Tool(
    'Moon',
    'Phase, rise/set and next phases',
    Icons.nightlight_round,
    (_) => const MoonPage(),
  ),
  _Tool(
    'Field of view',
    'Angle of view and crop factor',
    Icons.crop_free,
    (_) => const FieldOfViewPage(),
  ),
  _Tool(
    'Exposure equivalence',
    'Long exposure with ISO/aperture changes',
    Icons.timelapse,
    (_) => const LongExposurePage(),
  ),
  _Tool(
    'Pixel resolution',
    'Arcseconds per pixel',
    Icons.grid_on,
    (_) => const PixelResolutionPage(),
  ),
  _Tool(
    'Limiting magnitude',
    'Faintest star for an exposure',
    Icons.star_outline,
    (_) => const LimitingMagnitudePage(),
  ),
  _Tool(
    'Minimum distance',
    'Distance to frame an object',
    Icons.straighten,
    (_) => const MinimumDistancePage(),
  ),
  _Tool(
    'Exposure value',
    'EV100 for aperture, shutter and ISO',
    Icons.exposure,
    (_) => const EvPage(),
  ),
  _Tool(
    'ND filter',
    'Stops, density and exposure time',
    Icons.filter_b_and_w,
    (_) => const NdFilterPage(),
  ),
  _Tool(
    'Star trails',
    '500 and NPF rules',
    Icons.auto_awesome,
    (_) => const StarTrailPage(),
  ),
  _Tool(
    'Timelapse',
    'Frames, interval and clip length',
    Icons.movie_filter,
    (_) => const TimelapsePage(),
  ),
  _Tool(
    'Flash',
    'Guide number range and aperture',
    Icons.flash_on,
    (_) => const FlashPage(),
  ),
  _Tool(
    'Milky Way',
    'Core visibility window and Moon interference',
    Icons.blur_on,
    (_) => const MilkyWayPage(),
  ),
  _Tool(
    'Camera database',
    'Sensor sizes and pixel pitch',
    Icons.photo_camera,
    (_) => const GearPage(),
  ),
];

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PhotoTools')),
      body: LayoutBuilder(
        builder: (context, c) {
          final columns = (c.maxWidth / 280).floor().clamp(1, 4);
          return GridView.count(
            padding: const EdgeInsets.all(16),
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: [
              for (final t in _tools)
                Card.filled(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () =>
                        Navigator.of(context)
                            .push(MaterialPageRoute<void>(builder: t.builder)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(t.icon, size: 36),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                Text(
                                  t.subtitle,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
