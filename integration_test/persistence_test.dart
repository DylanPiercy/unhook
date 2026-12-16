import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:unhook/core/exceptions/exceptions.dart';
import 'package:unhook/core/services/local_persistence_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Native SQLite saves snapshots and rejects stale writes', (
    _,
  ) async {
    const service = LocalPersistenceService();
    final original = await service.readConfiguration();
    try {
      final saved = await service.saveConfiguration(
        original.copyWith(appBlockingEnabled: !original.appBlockingEnabled),
      );
      const secondService = LocalPersistenceService();
      final restored = await secondService.readConfiguration();
      expect(restored.masterEnabled, original.masterEnabled);
      expect(restored.appBlockingEnabled, !original.appBlockingEnabled);
      expect(restored.webBlockingEnabled, original.webBlockingEnabled);
      expect(restored.revision, original.revision + 1);
      expect(restored.revision, saved.revision);
      await expectLater(
        service.saveConfiguration(original),
        throwsA(isA<ConfigurationConflictException>()),
      );
    } finally {
      // Restore the original preferences on the test device, not the old revision.
      final current = await service.readConfiguration();
      await service.saveConfiguration(
        current.copyWith(
          masterEnabled: original.masterEnabled,
          appBlockingEnabled: original.appBlockingEnabled,
          webBlockingEnabled: original.webBlockingEnabled,
        ),
      );
    }
  });
}
