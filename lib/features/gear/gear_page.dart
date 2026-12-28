import 'package:material_ui/material_ui.dart';

import '../../data/gear.dart';
import '../../data/settings.dart';

/// Searchable camera list. When opened with [pick] the selection is returned.
class GearPage extends StatefulWidget {
  const GearPage({super.key, this.pick = false});

  final bool pick;

  @override
  State<GearPage> createState() => _GearPageState();
}

class _GearPageState extends State<GearPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final results = searchCameras(query);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pick ? 'Choose camera' : 'Camera database'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Search',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, i) {
                final c = results[i];
                return ListTile(
                  title: Text(c.name),
                  subtitle: Text(
                    '${c.widthMm} × ${c.heightMm} mm · '
                    '${c.megapixels.toStringAsFixed(1)} MP · '
                    '${c.pixelPitchUm.toStringAsFixed(2)} µm · crop ${c.cropFactor.toStringAsFixed(2)}',
                  ),
                  onTap: widget.pick
                      ? () => Navigator.of(context).pop(c)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the picker and returns the chosen camera, if any.
Future<CameraSpec?> pickCamera(BuildContext context) => Navigator.of(context)
    .push<CameraSpec>(
      MaterialPageRoute(builder: (_) => const GearPage(pick: true)),
    );

/// Button that picks a camera, remembers it, and re-applies the remembered
/// camera when the screen opens.
class PickCameraButton extends StatefulWidget {
  const PickCameraButton({super.key, required this.onPicked});

  final ValueChanged<CameraSpec> onPicked;

  @override
  State<PickCameraButton> createState() => _PickCameraButtonState();
}

class _PickCameraButtonState extends State<PickCameraButton> {
  @override
  void initState() {
    super.initState();
    final saved = SettingsScope.maybeOf(context)?.camera;
    if (saved != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onPicked(saved);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.maybeOf(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.photo_camera),
        label: Text(settings?.camera?.name ?? 'Pick camera'),
        onPressed: () async {
          final c = await pickCamera(context);
          if (c == null) return;
          await settings?.setCamera(c);
          widget.onPicked(c);
        },
      ),
    );
  }
}
