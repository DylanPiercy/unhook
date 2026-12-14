import 'package:material_ui/material_ui.dart';

/// Temporary content for features that have not yet been implemented.
class FeaturePlaceholder extends StatelessWidget {
  const FeaturePlaceholder({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}
