import 'package:material_ui/material_ui.dart';
import 'package:unhook/core/constants/app_constants.dart';
import 'package:unhook/features/dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:unhook/app/views/app_shell.dart';
import 'package:unhook/shared/theme/app_themes.dart';

/// Root application that owns app-wide presentation dependencies.
class UnhookApp extends StatefulWidget {
  const UnhookApp({super.key});

  @override
  State<UnhookApp> createState() => _UnhookAppState();
}

class _UnhookAppState extends State<UnhookApp> {
  // Keep the ViewModel alive for the lifetime of the application.
  final DashboardViewModel _dashboardViewModel = DashboardViewModel();

  @override
  void dispose() {
    _dashboardViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.name,
      debugShowCheckedModeBanner: false,
      theme: AppThemes.light(),
      darkTheme: AppThemes.dark(),
      themeMode: ThemeMode.system,
      home: AppShell(viewModel: _dashboardViewModel),
    );
  }
}
