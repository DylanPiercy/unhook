import 'package:material_ui/material_ui.dart';
import 'package:unhook/shared/theme/app_icons.dart';

import 'package:unhook/shared/dialogs/app_dialog.dart';

/// Returns true only when the user explicitly confirms the action.
Future<bool> showConfirmActionDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  IconData icon = AppIcons.warningAmberRounded,
  AppDialogTone tone = AppDialogTone.standard,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => ConfirmActionDialog(
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText,
      icon: icon,
      tone: tone,
    ),
  );

  return result ?? false;
}

/// Shared confirmation dialog for reversible/non-destructive choices.
///
/// Irreversible actions should use a dedicated confirmation flow.
class ConfirmActionDialog extends StatelessWidget {
  const ConfirmActionDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.icon = AppIcons.warningAmberRounded,
    this.tone = AppDialogTone.standard,
  });

  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final IconData icon;
  final AppDialogTone tone;

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: title,
      icon: icon,
      tone: tone,
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelText),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmText),
        ),
      ],
    );
  }
}
