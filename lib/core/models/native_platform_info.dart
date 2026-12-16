import 'package:unhook/core/enums/native_platform.dart';

/// Identifies the native bridge, independently of service health.
class NativePlatformInfo {
  const NativePlatformInfo({
    required this.platform,
    required this.protocolVersion,
  });

  final NativePlatform platform;
  final int protocolVersion;
}
