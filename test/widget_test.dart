import 'package:flutter_test/flutter_test.dart';
import 'package:unhook/app/unhook_app.dart';

void main() {
  testWidgets('Application displays the dashboard without demo content', (
    tester,
  ) async {
    await tester.pumpWidget(const UnhookApp());

    expect(find.text('Unhook'), findsOneWidget);
    expect(find.text('Welcome to Unhook'), findsOneWidget);
    expect(find.text('Flutter Demo Home Page'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
