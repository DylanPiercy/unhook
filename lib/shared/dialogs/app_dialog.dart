import 'package:material_ui/material_ui.dart';

/// Semantic tone used to style a dialog header.
enum AppDialogTone { standard, info, warning, destructive }

/// Shared visual shell for specialised dialogs.
///
/// Callers provide content and actions; this widget handles layout and styling.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    this.subtitle,
    this.icon,
    this.iconWidget,
    this.tone = AppDialogTone.standard,
    this.headerTrailing,
    this.subtitleStyle,
    this.maxWidth = 520,
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 24,
    ),
    this.titlePadding = const EdgeInsets.fromLTRB(24, 22, 16, 10),
    this.contentPadding = const EdgeInsets.fromLTRB(20, 0, 20, 8),
    this.actionsPadding = const EdgeInsets.fromLTRB(16, 4, 16, 14),
  }) : assert(icon == null || iconWidget == null);

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? iconWidget;
  final AppDialogTone tone;
  final Widget? headerTrailing;
  final TextStyle? subtitleStyle;
  final Widget content;
  final List<Widget> actions;
  final double maxWidth;
  final EdgeInsets insetPadding;
  final EdgeInsets titlePadding;
  final EdgeInsets contentPadding;
  final EdgeInsets actionsPadding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final destructive = tone == AppDialogTone.destructive;
    final warning = tone == AppDialogTone.warning;
    final iconBackground = destructive
        ? colorScheme.errorContainer
        : warning
        ? colorScheme.secondaryContainer
        : colorScheme.primaryContainer;
    final iconForeground = destructive
        ? colorScheme.onErrorContainer
        : warning
        ? colorScheme.onSecondaryContainer
        : colorScheme.onPrimaryContainer;

    // Build the header with optional icon, subtitle and trailing content.
    final titleWidget = Row(
      children: [
        if (icon != null || iconWidget != null) ...[
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: iconWidget ?? Icon(icon, color: iconForeground, size: 24),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style:
                      subtitleStyle ??
                      Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ],
          ),
        ),
        if (headerTrailing != null) ...[
          const SizedBox(width: 8),
          headerTrailing!,
        ],
      ],
    );

    return AlertDialog(
      scrollable: true,
      insetPadding: insetPadding,
      titlePadding: titlePadding,
      contentPadding: contentPadding,
      actionsPadding: actionsPadding,
      title: titleWidget,
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: content,
      ),
      actions: actions,
    );
  }
}
