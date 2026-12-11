import 'package:flutter_test/flutter_test.dart';
import 'package:jlt_app_theme_handler/jlt_app_theme_handler.dart';
import 'package:jlt_app_ui_elements_example/main.dart';

void main() {
  testWidgets('example app shows the UI elements overview', (tester) async {
    await tester.pumpWidget(ExampleApp(theme: AppTheme()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('UI elements'), findsOneWidget);
    expect(find.text('Components'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Components').first);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Settings widgets'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
