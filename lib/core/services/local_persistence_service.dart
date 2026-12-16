import 'package:unhook/core/models/blocking_configuration.dart';
import 'package:unhook/core/models/native_bridge_exception.dart';
import 'package:unhook/core/platform/persistence_channel.dart';

/// Indicates that a newer configuration must be read before retrying a write.
class ConfigurationConflictException implements Exception {
  const ConfigurationConflictException();
}

/// Provides access to the authoritative native configuration store.
class LocalPersistenceService {
  const LocalPersistenceService({this._channel = const PersistenceChannel()});

  final PersistenceChannel _channel;

  Future<BlockingConfiguration> readConfiguration() =>
      _channel.readConfiguration();

  /// Saves a complete snapshot atomically and returns its new revision.
  /// Throws [ConfigurationConflictException] if another writer has updated it.
  Future<BlockingConfiguration> saveConfiguration(
    BlockingConfiguration configuration,
  ) async {
    // Reserve space for the next revision in the signed 64-bit SQLite value.
    if (configuration.revision < 0 ||
        configuration.revision == 0x7fffffffffffffff) {
      throw ArgumentError.value(configuration.revision, 'revision');
    }
    try {
      return await _channel.saveConfiguration(configuration);
    } on NativeBridgeException catch (error) {
      if (error.error == NativeBridgeError.configurationConflict) {
        throw const ConfigurationConflictException();
      }
      rethrow;
    }
  }
}
