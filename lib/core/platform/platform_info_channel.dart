import 'package:flutter/services.dart';
import 'package:unhook/core/enums/native_platform.dart';
import 'package:unhook/core/models/native_platform_info.dart';
import 'package:unhook/core/platform/native_channel.dart';
import 'package:unhook/core/platform/platform_contract.dart';

/// Retrieves the identity and protocol version of the native implementation.
class PlatformInfoChannel {
  const PlatformInfoChannel({
    this._channel = const MethodChannel(PlatformContract.platformChannel),
  });

  final MethodChannel _channel;

  Future<NativePlatformInfo> readPlatformInfo() => NativeChannel.invoke(
    channel: _channel,
    method: PlatformContract.getPlatformInfo,
    decode: _decode,
  );

  NativePlatformInfo _decode(Map<String, Object?> response) {
    final platform = switch (response['platform']) {
      'android' => NativePlatform.android,
      'ios' => NativePlatform.ios,
      _ => throw const FormatException('Unknown native platform.'),
    };
    final version = response['protocolVersion'];
    if (version is! int || version < 1) {
      throw const FormatException('Invalid platform protocol version.');
    }

    return NativePlatformInfo(platform: platform, protocolVersion: version);
  }
}
