import 'package:material_ui/material_ui.dart';
import 'package:unhook/core/constants/app_constants.dart';
import 'package:unhook/features/dashboard/viewmodels/dashboard_viewmodel.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key, required this.viewModel});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) => Scaffold(
        appBar: AppBar(title: const Text(AppConstants.name)),
        body: const Center(child: Text('Welcome to Unhook')),
      ),
    );
  }
}
