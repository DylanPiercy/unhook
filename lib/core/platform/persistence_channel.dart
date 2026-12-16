import 'package:flutter/services.dart';
import 'package:unhook/core/models/blocking_configuration.dart';
import 'package:unhook/core/platform/native_channel.dart';
import 'package:unhook/core/platform/platform_contract.dart';

/// Transports typed configuration snapshots to and from the native database.
class PersistenceChannel {
  const PersistenceChannel({
    this._channel = const MethodChannel(PlatformContract.persistenceChannel),
  });

  final MethodChannel _channel;

  Future<BlockingConfiguration> readConfiguration() => NativeChannel.invoke(
    channel: _channel,
    method: PlatformContract.readConfiguration,
    decode: _decode,
  );

  Future<BlockingConfiguration> saveConfiguration(
    BlockingConfiguration configuration,
  ) => NativeChannel.invoke(
    channel: _channel,
    method: PlatformContract.saveConfiguration,
    arguments: <String, Object>{
      'masterEnabled': configuration.masterEnabled,
      'appBlockingEnabled': configuration.appBlockingEnabled,
      'webBlockingEnabled': configuration.webBlockingEnabled,
      'revision': configuration.revision,
    },
    decode: _decode,
  );

  BlockingConfiguration _decode(Map<String, Object?> response) {
    final masterEnabled = response['masterEnabled'];
    final appBlockingEnabled = response['appBlockingEnabled'];
    final webBlockingEnabled = response['webBlockingEnabled'];
    final revision = response['revision'];
    if (masterEnabled is! bool ||
        appBlockingEnabled is! bool ||
        webBlockingEnabled is! bool ||
        revision is! int ||
        revision < 0) {
      throw const FormatException('Invalid configuration snapshot.');
    }
    return BlockingConfiguration(
      masterEnabled: masterEnabled,
      appBlockingEnabled: appBlockingEnabled,
      webBlockingEnabled: webBlockingEnabled,
      revision: revision,
    );
  }
}
