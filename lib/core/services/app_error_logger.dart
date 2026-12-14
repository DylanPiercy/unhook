import 'dart:developer' as developer;

import 'package:unhook/core/constants/app_constants.dart';

/// Reports diagnostics to the developer log without storing them in app data.
/// Only fixed diagnostic messages should be supplied as context.
class AppErrorLogger {
  const AppErrorLogger();

  /// Records an error type and stack trace with a fixed diagnostic context.
  void record(Object error, StackTrace stackTrace, {required String context}) {
    // Exception messages can contain private paths or user-provided values.
    developer.log(
      context,
      name: AppConstants.name,
      error: error.runtimeType.toString(),
      stackTrace: stackTrace,
      level: 1000,
    );
  }
}
