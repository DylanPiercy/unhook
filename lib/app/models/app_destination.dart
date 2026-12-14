/// Screens accessible from the home dashboard.
enum AppDestination {
  blocking('Blocking'),
  schedules('Schedules'),
  activity('Activity'),
  settings('Settings');

  const AppDestination(this.label);

  final String label;
}
