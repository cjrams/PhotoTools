import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phototools/features/calculators/calculators.dart';
import 'package:phototools/features/calculators/new_tools.dart';
import 'package:phototools/features/moon/moon_page.dart';
import 'package:phototools/features/sun/sun_page.dart';
import 'package:phototools/main.dart';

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
}
