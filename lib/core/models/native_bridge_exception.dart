/// Platform-independent failure categories understood by feature services.
enum NativeBridgeError {
  unavailable,
  invalidRequest,
  configurationConflict,
  persistenceFailure,
  invalidResponse,
  incompatibleProtocol,
  internalFailure,
}

/// A safe error contract that does not expose native exception details.
class NativeBridgeException implements Exception {
  const NativeBridgeException(this.error);

  final NativeBridgeError error;

  @override
  String toString() => 'NativeBridgeException: ${error.name}';
}
