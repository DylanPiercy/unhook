import 'package:unhook/core/enums/native_bridge_error.dart';
import 'package:unhook/core/exceptions/exceptions.dart';
import 'package:unhook/core/models/native_platform_info.dart';
import 'package:unhook/core/platform/platform_contract.dart';
import 'package:unhook/core/platform/platform_info_channel.dart';

/// Checks compatibility with the native bridge without depending on Android APIs.
class NativePlatformService {
  const NativePlatformService({this._channel = const PlatformInfoChannel()});

  final PlatformInfoChannel _channel;

  /// Verifies the bridge protocol before native features are used.
  Future<NativePlatformInfo> readPlatformInfo() async {
    final info = await _channel.readPlatformInfo();
    if (info.protocolVersion != PlatformContract.version) {
      throw const NativeBridgeException(NativeBridgeError.incompatibleProtocol);
    }
    return info;
  }
}
