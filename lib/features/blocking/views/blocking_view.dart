import 'package:material_ui/material_ui.dart';
import 'package:unhook/shared/widgets/feature_placeholder.dart';

class BlockingView extends StatelessWidget {
  const BlockingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholder(
      message: 'Blocking is not yet implemented.',
    );
  }
}
