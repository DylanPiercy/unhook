import 'package:material_ui/material_ui.dart';
import 'package:unhook/app/models/app_destination.dart';
import 'package:unhook/core/constants/app_constants.dart';
import 'package:unhook/features/activity/views/activity_view.dart';
import 'package:unhook/features/blocking/views/blocking_view.dart';
import 'package:unhook/features/dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:unhook/features/dashboard/views/dashboard_view.dart';
import 'package:unhook/features/scheduling/views/schedules_view.dart';
import 'package:unhook/features/settings/views/settings_view.dart';
import 'package:unhook/shared/theme/app_icons.dart';

/// Provides dashboard-driven navigation to the application's features.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.viewModel});

  final DashboardViewModel viewModel;

  /// Opens a feature on its own route, preserving the home dashboard.
  void _openDestination(BuildContext context, AppDestination destination) {
    final page = switch (destination) {
      AppDestination.blocking => const BlockingView(),
      AppDestination.schedules => const SchedulesView(),
      AppDestination.activity => const ActivityView(),
      AppDestination.settings => const SettingsView(),
    };

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(destination.label)),
          body: SafeArea(child: page),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.name),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(AppIcons.settings),
            onPressed: () => _openDestination(context, AppDestination.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: DashboardView(
          viewModel: viewModel,
          onDestinationSelected: (destination) =>
              _openDestination(context, destination),
        ),
      ),
    );
  }
}
