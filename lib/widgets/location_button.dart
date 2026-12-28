import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves the device position at low accuracy (enough for astronomy).
/// Throws a [String] message when location is unavailable.
Future<Position> locateDevice() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw 'Location services are disabled.';
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw 'Location permission denied.';
  }
  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.low,
      timeLimit: Duration(seconds: 15),
    ),
  );
}

/// Button that fills the observer location from the device position.
class LocationButton extends StatefulWidget {
  const LocationButton({
    super.key,
    required this.onLocated,
    this.locate = locateDevice,
  });

  final void Function(double latitude, double longitude) onLocated;
  final Future<Position> Function() locate;

  @override
  State<LocationButton> createState() => _LocationButtonState();
}

class _LocationButtonState extends State<LocationButton> {
  bool _busy = false;

  Future<void> _update() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final p = await widget.locate();
      widget.onLocated(p.latitude, p.longitude);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e is String ? e : 'Could not get the current location.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Use current location',
    onPressed: _busy ? null : _update,
    icon: _busy
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.my_location),
  );
}
