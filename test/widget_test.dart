import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phototools/features/calculators/calculators.dart';
import 'package:phototools/features/calculators/new_tools.dart';
import 'package:phototools/data/gear.dart';
import 'package:phototools/data/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:phototools/features/milkyway/milky_way_page.dart';
import 'package:phototools/features/moon/moon_page.dart';
import 'package:phototools/features/sun/sun_page.dart';
import 'package:geolocator/geolocator.dart';
import 'package:phototools/main.dart';
import 'package:phototools/widgets/location_button.dart';

void main() {
  testWidgets('home lists tools and opens DoF calculator', (tester) async {
    await tester.pumpWidget(const PhotoToolsApp());
    expect(find.text('Hyperfocal & DoF'), findsOneWidget);
    await tester.tap(find.text('Hyperfocal & DoF'));
    await tester.pumpAndSettle();
    // 50 mm, f/4, CoC 0.029 -> H = 50²/(4*0.029)+50 = 21.60 m
    expect(
      tester.widget<Text>(find.byKey(const Key('Hyperfocal'))).data,
      '21.60 m',
    );
  });

  testWidgets('sun page shows computed solar noon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: SunPage(initialDate: DateTime(2026, 6, 21))),
    );
    expect(find.text('Solar noon'), findsOneWidget);
    expect(find.text('—'), findsNothing);
  });

  testWidgets('moon page shows illumination and next phases', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: MoonPage(initialDate: DateTime(1992, 4, 12))),
    );
    expect(find.text('Illuminated'), findsOneWidget);
    expect(find.text('Next full moon'), findsOneWidget);
    expect(find.text('—'), findsNothing);
  });

  testWidgets('field of view page computes 50 mm / 36 mm', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FieldOfViewPage()));
    expect(
      tester.widget<Text>(find.byKey(const Key('Horizontal'))).data,
      '39.60°',
    );
  });

  testWidgets('NPF screen shows rule results', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StarTrailPage()));
    // 24 mm, crop 1.5 -> 500/36 = 13.9 s
    expect(
      tester.widget<Text>(find.byKey(const Key('500 rule'))).data,
      '13.9 s',
    );
  });

  testWidgets('ND screen shows factor for 6 stops', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: NdFilterPage()));
    expect(tester.widget<Text>(find.byKey(const Key('Factor'))).data, 'ND64');
  });

  testWidgets('picking a camera fills in pixel size', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PixelResolutionPage()));
    await tester.tap(find.text('Pick camera'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ASI294');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ZWO ASI294MC'));
    await tester.pumpAndSettle();
    // 600 mm, 19.1 mm / 4144 px = 4.60 µm -> 206265/600*4.609 = 1.58e3 ″? (per µm)
    final pitch = cameraCatalog
        .firstWhere((c) => c.model == 'ASI294MC')
        .pixelPitchUm;
    expect(
      tester.widget<Text>(find.byKey(const Key('Image scale'))).data,
      '${(206265 / 600 * pitch).toStringAsFixed(2)} ″/px',
    );
  });

  test('catalog pixel pitch', () {
    final a7 = cameraCatalog.firstWhere((c) => c.model == 'A7 IV');
    expect(a7.pixelPitchUm, closeTo(5.12, 0.02));
    expect(searchCameras('zwo').every((c) => c.brand == 'ZWO'), isTrue);
    expect(searchCameras('nonexistent'), isEmpty);
  });

  testWidgets('saved location and camera are restored', (tester) async {
    SharedPreferences.setMockInitialValues({
      'latitude': 51.5,
      'longitude': -0.12,
      'camera': 'ZWO ASI294MC',
    });
    final settings = await AppSettings.load();
    await tester.pumpWidget(
      SettingsScope(
        settings: settings,
        child: MaterialApp(home: SunPage(initialDate: DateTime(2026, 6, 21))),
      ),
    );
    expect(find.widgetWithText(TextField, '51.5'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '51.5'), '48.85');
    expect(settings.latitude, 48.85);
    expect(settings.longitude, -0.12);

    await tester.pumpWidget(
      SettingsScope(
        settings: settings,
        child: const MaterialApp(home: PixelResolutionPage()),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('ZWO ASI294MC'), findsOneWidget);
    final pitch = settings.camera!.pixelPitchUm;
    expect(
      tester.widget<Text>(find.byKey(const Key('Image scale'))).data,
      '${(206265 / 600 * pitch).toStringAsFixed(2)} ″/px',
    );
  });

  testWidgets('Milky Way page reports a window in July and none in December', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: MilkyWayPage(initialDate: DateTime(2026, 7, 14))),
    );
    expect(find.text('Peak core altitude'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('verdict'))).data,
      contains('Moon'),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MilkyWayPage(
          key: const Key("dec"),
          initialDate: DateTime(2026, 12, 21),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Peak core altitude'), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('verdict'))).data,
      contains('not visible'),
    );
  });

  testWidgets('location button reports position or shows the error', (
    tester,
  ) async {
    double? lat, lon;
    var fail = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LocationButton(
            onLocated: (a, o) {
              lat = a;
              lon = o;
            },
            locate: () async {
              if (fail) throw 'Location permission denied.';
              return Position(
                latitude: 41.5,
                longitude: 2.1,
                timestamp: DateTime(2026),
                accuracy: 1000,
                altitude: 0,
                altitudeAccuracy: 0,
                heading: 0,
                headingAccuracy: 0,
                speed: 0,
                speedAccuracy: 0,
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.my_location));
    await tester.pump();
    expect([lat, lon], [41.5, 2.1]);

    fail = true;
    await tester.tap(find.byIcon(Icons.my_location));
    await tester.pump();
    expect(find.text('Location permission denied.'), findsOneWidget);
  });
}
