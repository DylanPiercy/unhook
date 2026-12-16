import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:unhook/core/enums/native_platform.dart';
import 'package:unhook/core/platform/platform_contract.dart';
import 'package:unhook/core/services/native_platform_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Native bridge reports its identity and contract version', (
    tester,
  ) async {
    const service = NativePlatformService();
    final info = await service.readPlatformInfo();
    final expected = switch (defaultTargetPlatform) {
      TargetPlatform.android => NativePlatform.android,
      TargetPlatform.iOS => NativePlatform.ios,
      _ => throw UnsupportedError(
        'Native bridge test requires Android or iOS.',
      ),
    };

    expect(info.platform, expected);
    expect(info.protocolVersion, PlatformContract.version);
  });
}
