import 'package:material_ui/material_ui.dart';
import 'package:unhook/shared/theme/app_icons.dart';

import 'package:unhook/shared/dialogs/app_dialog.dart';

/// Presents an informational message until dismissed.
Future<void> showInfoDialog({
  required BuildContext context,
  required String title,
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => InfoDialog(title: title, message: message),
  );
}

/// Shared information-only dialog used by info-icon actions.
class InfoDialog extends StatelessWidget {
  const InfoDialog({super.key, required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: title,
      icon: AppIcons.infoOutlineRounded,
      tone: AppDialogTone.info,
      content: Text(message),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Got It!'),
        ),
      ],
    );
  }
}
