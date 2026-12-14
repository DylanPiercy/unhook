import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unhook/app/unhook_app.dart';
import 'package:unhook/shared/widgets/dashboard_action_card.dart';

void main() {
  testWidgets('Home uses dashboard cards without a navigation bar', (
    tester,
  ) async {
    await tester.pumpWidget(const UnhookApp());
    expect(find.text('Unhook'), findsOneWidget);
    expect(find.text('Welcome to Unhook'), findsOneWidget);
    expect(find.byType(DashboardActionCard), findsNWidgets(3));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard cards open their screens and return Home', (
    tester,
  ) async {
    await tester.pumpWidget(const UnhookApp());
    for (final label in ['Blocking', 'Schedules', 'Activity']) {
      await tester.tap(find.widgetWithText(DashboardActionCard, label));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, label), findsOneWidget);
      expect(find.text('$label is not yet implemented.'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Unhook'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings cog opens Settings and returns Home', (tester) async {
    await tester.pumpWidget(const UnhookApp());
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);
    expect(find.text('Settings is not yet implemented.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Unhook'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
