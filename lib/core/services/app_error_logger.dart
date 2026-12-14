import 'dart:developer' as developer;

import 'package:unhook/core/constants/app_constants.dart';

/// Reports diagnostics locally without transmitting or retaining user data.
/// Only fixed diagnostic messages should be supplied as context.
class AppErrorLogger {
  const AppErrorLogger();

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
