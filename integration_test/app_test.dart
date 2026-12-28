import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:phototools/main.dart' as app;

Future<void> openTool(WidgetTester tester, String title) async {
  final tile = find.text(title);
  await tester.scrollUntilVisible(
    tile,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('real app: DoF, Milky Way, location button and back navigation', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await openTool(tester, 'Hyperfocal & DoF');
    expect(
      tester.widget<Text>(find.byKey(const Key('Hyperfocal'))).data,
      '21.60 m',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openTool(tester, 'Milky Way');
    expect(find.byKey(const Key('verdict')), findsOneWidget);
    expect(find.byKey(const Key('next-night')), findsWidgets);
    expect(find.byIcon(Icons.my_location), findsOneWidget);

    // Changing latitude to the far north in summer leaves no dark window.
    await tester.enterText(find.widgetWithText(TextField, 'Latitude °N'), '70');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict')), findsOneWidget);
  });
}
