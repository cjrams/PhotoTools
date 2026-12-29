import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'gear.dart';

/// User preferences persisted across launches: observer location and the
/// last selected camera.
class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs)
    : latitude = _prefs.getDouble(_latKey) ?? AppSettings.defaultLatitude,
      longitude = _prefs.getDouble(_lonKey) ?? AppSettings.defaultLongitude,
      cameraName = _prefs.getString(_cameraKey);

  /// Default observer location: Barcelona.
  static const defaultLatitude = 41.3874;
  static const defaultLongitude = 2.1686;

  static const _latKey = 'latitude';
  static const _lonKey = 'longitude';
  static const _cameraKey = 'camera';

  final SharedPreferences _prefs;
  double latitude;
  double longitude;
  String? cameraName;

  static Future<AppSettings> load() async =>
      AppSettings._(await SharedPreferences.getInstance());

  CameraSpec? get camera {
    for (final c in cameraCatalog) {
      if (c.name == cameraName) return c;
    }
    return null;
  }

  Future<void> setLocation(double lat, double lon) async {
    if (lat == latitude && lon == longitude) return;
    latitude = lat;
    longitude = lon;
    notifyListeners();
    await _prefs.setDouble(_latKey, lat);
    await _prefs.setDouble(_lonKey, lon);
  }

  Future<void> setCamera(CameraSpec camera) async {
    if (camera.name == cameraName) return;
    cameraName = camera.name;
    notifyListeners();
    await _prefs.setString(_cameraKey, camera.name);
  }
}

/// Makes [AppSettings] available to the widget tree.
class SettingsScope extends InheritedNotifier<AppSettings> {
  const SettingsScope({
    super.key,
    required AppSettings settings,
    required super.child,
  }) : super(notifier: settings);

  /// Returns the settings, or null when no scope is installed (e.g. in tests).
  static AppSettings? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SettingsScope>()?.notifier;
}
