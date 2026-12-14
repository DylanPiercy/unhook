import 'package:material_ui/material_ui.dart';
import 'package:unhook/shared/widgets/feature_placeholder.dart';

/// Placeholder for blocking schedules and usage limits.
class SchedulesView extends StatelessWidget {
  const SchedulesView({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      message: 'Schedules is not yet implemented.',
    );
  }
}
