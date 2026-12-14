import 'package:material_ui/material_ui.dart';

import 'package:unhook/shared/theme/app_icons.dart';

/// Centralised toast/snackbar presentation for Unhook.
///
/// Screens should use these semantic helpers instead of constructing
/// [SnackBar] widgets directly so feedback stays consistent app-wide.
abstract final class AppToast {
  static void success(BuildContext context, String message) =>
      _show(context, message, type: _AppToastType.success);

  static void error(BuildContext context, String message) =>
      _show(context, message, type: _AppToastType.error);

  static void warning(BuildContext context, String message) =>
      _show(context, message, type: _AppToastType.warning);

  static void info(BuildContext context, String message) =>
      _show(context, message, type: _AppToastType.info);

  static void _show(
    BuildContext context,
    String message, {
    required _AppToastType type,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final (backgroundColor, foregroundColor, icon, duration) = switch (type) {
      _AppToastType.success => (
        colorScheme.primaryContainer,
        colorScheme.onPrimaryContainer,
        AppIcons.checkCircleRounded,
        const Duration(seconds: 3),
      ),
      _AppToastType.error => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        AppIcons.errorOutlineRounded,
        const Duration(seconds: 5),
      ),
      _AppToastType.warning => (
        colorScheme.secondaryContainer,
        colorScheme.onSecondaryContainer,
        AppIcons.warningAmberRounded,
        const Duration(seconds: 4),
      ),
      _AppToastType.info => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
        AppIcons.infoOutlineRounded,
        const Duration(seconds: 3),
      ),
    };

    // Replace existing feedback rather than queueing stale messages.
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: duration,
          backgroundColor: backgroundColor,
          content: Row(
            children: [
              Icon(icon, color: foregroundColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message, style: TextStyle(color: foregroundColor)),
              ),
            ],
          ),
        ),
      );
  }
}

enum _AppToastType { success, error, warning, info }
