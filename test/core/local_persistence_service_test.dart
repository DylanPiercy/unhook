import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unhook/core/services/local_persistence_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.lifeloom.unhook/persistence');
  const service = LocalPersistenceService();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const initial = <String, Object>{
    'masterEnabled': false,
    'appBlockingEnabled': false,
    'webBlockingEnabled': false,
    'revision': 0,
  };

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('Reads typed configuration from the native channel', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'readConfiguration');
      return initial;
    });
    final configuration = await service.readConfiguration();
    expect(configuration.masterEnabled, isFalse);
    expect(configuration.appBlockingEnabled, isFalse);
    expect(configuration.webBlockingEnabled, isFalse);
    expect(configuration.revision, 0);
  });

  test('Saves complete snapshots and returns the new revision', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'readConfiguration') return initial;
      expect(call.method, 'saveConfiguration');
      expect(call.arguments, {...initial, 'masterEnabled': true});
      return {...initial, 'masterEnabled': true, 'revision': 1};
    });
    final original = await service.readConfiguration();
    final saved = await service.saveConfiguration(
      original.copyWith(masterEnabled: true),
    );
    expect(saved.masterEnabled, isTrue);
    expect(saved.revision, 1);
  });

  test('Translates stale configuration errors into typed conflicts', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'readConfiguration') return initial;
      throw PlatformException(code: 'configuration_conflict');
    });
    final configuration = await service.readConfiguration();
    await expectLater(
      service.saveConfiguration(configuration),
      throwsA(isA<ConfigurationConflictException>()),
    );
  });

  test('Rejects malformed native responses', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => {...initial, 'revision': -1},
    );
    await expectLater(service.readConfiguration(), throwsFormatException);
  });
}
