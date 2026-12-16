/// Channel identifiers and protocol version shared by native implementations.
abstract final class PlatformContract {
  static const int version = 1;

  static const String platformChannel = 'com.lifeloom.unhook/platform';
  static const String persistenceChannel = 'com.lifeloom.unhook/persistence';

  static const String getPlatformInfo = 'getPlatformInfo';
  static const String readConfiguration = 'readConfiguration';
  static const String saveConfiguration = 'saveConfiguration';
}
