import 'package:flutter/services.dart';
import 'package:unhook/core/models/blocking_configuration.dart';

/// Transports typed configuration snapshots to and from the native database.
class PersistenceChannel {
  const PersistenceChannel({
    MethodChannel channel = const MethodChannel(
      'com.lifeloom.unhook/persistence',
    ),
    // ignore: prefer_initializing_formals
  }) : _channel = channel;

  final MethodChannel _channel;

  Future<BlockingConfiguration> readConfiguration() async {
    final response = await _channel.invokeMapMethod<String, Object?>(
      'readConfiguration',
    );
    return _decode(response);
  }

  Future<BlockingConfiguration> saveConfiguration(
    BlockingConfiguration configuration,
  ) async {
    final response = await _channel.invokeMapMethod<String, Object?>(
      'saveConfiguration',
      <String, Object>{
        'masterEnabled': configuration.masterEnabled,
        'appBlockingEnabled': configuration.appBlockingEnabled,
        'webBlockingEnabled': configuration.webBlockingEnabled,
        'revision': configuration.revision,
      },
    );
    return _decode(response);
  }

  BlockingConfiguration _decode(Map<String, Object?>? response) {
    final masterEnabled = response?['masterEnabled'];
    final appBlockingEnabled = response?['appBlockingEnabled'];
    final webBlockingEnabled = response?['webBlockingEnabled'];
    final revision = response?['revision'];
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
