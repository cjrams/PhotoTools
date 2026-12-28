import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
}
