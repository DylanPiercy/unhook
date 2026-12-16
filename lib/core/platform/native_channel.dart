import 'package:flutter/services.dart';
import 'package:unhook/core/enums/native_bridge_error.dart';
import 'package:unhook/core/exceptions/exceptions.dart';

/// Normalises native transport failures and decodes typed responses.
///
/// Maps remain confined to platform adapters; services receive domain models.
abstract final class NativeChannel {
  static Future<T> invoke<T>({
    required MethodChannel channel,
    required String method,
    required T Function(Map<String, Object?> response) decode,
    Map<String, Object>? arguments,
  }) async {
    final Map<String, Object?>? response;
    try {
      response = await channel.invokeMapMethod<String, Object?>(
        method,
        arguments,
      );
    } on MissingPluginException {
      throw const NativeBridgeException(NativeBridgeError.unavailable);
    } on PlatformException catch (error) {
      throw NativeBridgeException(_translateError(error.code));
    } on FormatException {
      throw const NativeBridgeException(NativeBridgeError.invalidResponse);
    } on TypeError {
      throw const NativeBridgeException(NativeBridgeError.invalidResponse);
    }

    if (response == null) {
      throw const NativeBridgeException(NativeBridgeError.invalidResponse);
    }

    try {
      return decode(response);
    } on FormatException {
      throw const NativeBridgeException(NativeBridgeError.invalidResponse);
    } on TypeError {
      throw const NativeBridgeException(NativeBridgeError.invalidResponse);
    }
  }

  static NativeBridgeError _translateError(String code) => switch (code) {
    'invalid_configuration' ||
    'invalid_request' => NativeBridgeError.invalidRequest,
    'configuration_conflict' => NativeBridgeError.configurationConflict,
    'persistence_error' => NativeBridgeError.persistenceFailure,
    'unsupported' => NativeBridgeError.unavailable,
    _ => NativeBridgeError.internalFailure,
  };
}
