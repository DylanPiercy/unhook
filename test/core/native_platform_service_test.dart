import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unhook/core/enums/native_bridge_error.dart';
import 'package:unhook/core/enums/native_platform.dart';
import 'package:unhook/core/exceptions/exceptions.dart';
import 'package:unhook/core/platform/platform_contract.dart';
import 'package:unhook/core/platform/platform_info_channel.dart';
import 'package:unhook/core/services/native_platform_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(PlatformContract.platformChannel);
  const service = NativePlatformService(
    channel: PlatformInfoChannel(channel: channel),
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  Matcher failure(NativeBridgeError expected) => throwsA(
    isA<NativeBridgeException>().having(
      (error) => error.error,
      'error',
      expected,
    ),
  );

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  for (final platform in NativePlatform.values) {
    test('Reads a compatible ${platform.name} bridge', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, PlatformContract.getPlatformInfo);
        expect(call.arguments, isNull);
        return {
          'platform': platform.name,
          'protocolVersion': PlatformContract.version,
        };
      });

      final info = await service.readPlatformInfo();
      expect(info.platform, platform);
      expect(info.protocolVersion, PlatformContract.version);
    });
  }

  test('Rejects incompatible protocol versions', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => {
        'platform': 'android',
        'protocolVersion': PlatformContract.version + 1,
      },
    );

    await expectLater(
      service.readPlatformInfo(),
      failure(NativeBridgeError.incompatibleProtocol),
    );
  });

  test('Rejects malformed platform responses', () async {
    for (final response in [
      null,
      'not a map',
      {'platform': 'unknown', 'protocolVersion': 1},
      {'platform': 'android', 'protocolVersion': '1'},
      {'platform': 'android', 'protocolVersion': 0},
    ]) {
      messenger.setMockMethodCallHandler(channel, (_) async => response);

      await expectLater(
        service.readPlatformInfo(),
        failure(NativeBridgeError.invalidResponse),
      );
    }
  });

  test('Reports a missing native implementation', () async {
    messenger.setMockMethodCallHandler(channel, null);

    await expectLater(
      service.readPlatformInfo(),
      failure(NativeBridgeError.unavailable),
    );
  });

  test('Maps native failures without exposing native details', () async {
    const errors = {
      'invalid_request': NativeBridgeError.invalidRequest,
      'invalid_configuration': NativeBridgeError.invalidRequest,
      'configuration_conflict': NativeBridgeError.configurationConflict,
      'persistence_error': NativeBridgeError.persistenceFailure,
      'unsupported': NativeBridgeError.unavailable,
      'unrecognised_code': NativeBridgeError.internalFailure,
    };

    for (final entry in errors.entries) {
      messenger.setMockMethodCallHandler(channel, (_) async {
        throw PlatformException(
          code: entry.key,
          message: 'Sensitive native message',
          details: 'Sensitive native details',
        );
      });

      await expectLater(
        service.readPlatformInfo(),
        throwsA(
          isA<NativeBridgeException>()
              .having((error) => error.error, 'error', entry.value)
              .having(
                (error) => error.toString(),
                'safe message',
                isNot(contains('Sensitive')),
              ),
        ),
      );
    }
  });
}
