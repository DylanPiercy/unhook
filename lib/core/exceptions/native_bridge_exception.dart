import 'package:unhook/core/enums/native_bridge_error.dart';

/// A safe error contract that does not expose native exception details.
class NativeBridgeException implements Exception {
  const NativeBridgeException(this.error);

  final NativeBridgeError error;

  @override
  String toString() => 'NativeBridgeException: ${error.name}';
}
