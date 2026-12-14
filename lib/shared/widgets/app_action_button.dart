import 'package:material_ui/material_ui.dart';
import 'package:unhook/shared/theme/app_icons.dart';

/// Shared action button that supports loading, disabled and destructive states.
class AppActionButton extends StatelessWidget {
  const AppActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconWidget,
    this.loadingLabel,
    this.isLoading = false,
    this.enabled = true,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? iconWidget;
  final String? loadingLabel;
  final bool isLoading;
  final bool enabled;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // Prevent repeated actions while an operation is in progress.
    final canPress = enabled && !isLoading && onPressed != null;
    final style = destructive
        ? FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          )
        : null;

    return FilledButton.icon(
      style: style,
      onPressed: canPress ? onPressed : null,
      icon: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : iconWidget ?? Icon(icon ?? AppIcons.checkRounded),
      label: Text(
        isLoading ? (loadingLabel ?? label) : label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
