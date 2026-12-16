import 'package:flutter/services.dart';
import 'package:unhook/core/models/blocking_configuration.dart';
import 'package:unhook/core/platform/persistence_channel.dart';

/// Indicates that a newer configuration must be read before retrying a write.
class ConfigurationConflictException implements Exception {
  const ConfigurationConflictException();
}

/// Provides access to the authoritative native configuration store.
class LocalPersistenceService {
  const LocalPersistenceService({
    PersistenceChannel channel = const PersistenceChannel(),
    // ignore: prefer_initializing_formals
  }) : _channel = channel;

  final PersistenceChannel _channel;

  Future<BlockingConfiguration> readConfiguration() =>
      _channel.readConfiguration();

  /// Saves a complete snapshot atomically and returns its new revision.
  /// Throws [ConfigurationConflictException] if another writer has updated it.
  Future<BlockingConfiguration> saveConfiguration(
    BlockingConfiguration configuration,
  ) async {
    if (configuration.revision < 0) {
      throw ArgumentError.value(configuration.revision, 'revision');
    }
    try {
      return await _channel.saveConfiguration(configuration);
    } on PlatformException catch (error) {
      if (error.code == 'configuration_conflict') {
        throw const ConfigurationConflictException();
      }
      rethrow;
    }
  }
}
