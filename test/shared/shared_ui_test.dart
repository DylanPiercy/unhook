import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unhook/shared/dialogs/confirm_action_dialog.dart';
import 'package:unhook/shared/theme/app_themes.dart';
import 'package:unhook/shared/widgets/app_action_button.dart';
import 'package:unhook/shared/widgets/error_state.dart';

void main() {
  test('Themes support light and dark Material 3', () {
    expect(AppThemes.light().brightness, Brightness.light);
    expect(AppThemes.dark().brightness, Brightness.dark);
    expect(AppThemes.light().useMaterial3, isTrue);
  });

  testWidgets('Loading action cannot be pressed', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppActionButton(
            label: 'Save',
            isLoading: true,
            onPressed: () => pressed = true,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(FilledButton));
    expect(pressed, isFalse);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Error state offers retry', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorState(
            message: 'Please try again.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Try Again'));
    expect(retried, isTrue);
  });

  testWidgets('Confirmation returns true when accepted', (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () async {
                  result = await showConfirmActionDialog(
                    context: context,
                    title: 'Continue?',
                    message: 'Confirm your choice.',
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });
}
