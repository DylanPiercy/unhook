import 'package:material_ui/material_ui.dart';
import 'package:unhook/app/models/app_destination.dart';
import 'package:unhook/features/dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:unhook/shared/theme/app_icons.dart';
import 'package:unhook/shared/widgets/dashboard_action_card.dart';

/// Home dashboard presenting feature entry points.
class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.viewModel,
    required this.onDestinationSelected,
  });

  final DashboardViewModel viewModel;

  /// Delegates route selection to the application shell.
  final ValueChanged<AppDestination> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Welcome to Unhook',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          DashboardActionCard(
            title: AppDestination.blocking.label,
            subtitle: 'Applications, websites, presets and profiles',
            icon: AppIcons.blocking,
            onTap: () => onDestinationSelected(AppDestination.blocking),
          ),
          DashboardActionCard(
            title: AppDestination.schedules.label,
            subtitle: 'Scheduled blocking and usage limits',
            icon: AppIcons.schedules,
            onTap: () => onDestinationSelected(AppDestination.schedules),
          ),
          DashboardActionCard(
            title: AppDestination.activity.label,
            subtitle: 'Activity history and statistics',
            icon: AppIcons.activity,
            onTap: () => onDestinationSelected(AppDestination.activity),
          ),
        ],
      ),
    );
  }
}
