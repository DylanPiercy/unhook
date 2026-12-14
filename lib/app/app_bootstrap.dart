import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:unhook/app/unhook_app.dart';
import 'package:unhook/core/services/app_error_logger.dart';

/// Configures error handlers before starting the Flutter application.
void bootstrapApp({AppErrorLogger logger = const AppErrorLogger()}) {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    logger.record(
      details.exception,
      details.stack ?? StackTrace.current,
      context: 'Flutter framework error',
    );
    if (kDebugMode) FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.record(error, stackTrace, context: 'Unhandled platform error');
    return true;
  };

  runApp(const UnhookApp());
}
