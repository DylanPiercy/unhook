/// Indicates that a newer configuration must be read before retrying a write.
class ConfigurationConflictException implements Exception {
  const ConfigurationConflictException();
}
