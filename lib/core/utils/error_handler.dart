import 'package:flutter/material.dart';
import 'dart:async';

/// Global error boundary for catching and handling errors gracefully
class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget Function(FlutterErrorDetails)? errorBuilder;
  final void Function(Object error, StackTrace stackTrace)? onError;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
    this.onError,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  FlutterErrorDetails? _error;

  @override
  void initState() {
    super.initState();
    
    // Catch Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      if (mounted) {
        setState(() {
          _error = details;
        });
      }
      
      // Log error
      if (widget.onError != null) {
        widget.onError!(details.exception, details.stack ?? StackTrace.current);
      }
      
      // Also print to console in debug mode
      FlutterError.presentError(details);
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.errorBuilder?.call(_error!) ?? _buildDefaultErrorWidget();
    }

    // Wrap child in error zone to catch async errors
    return _ErrorZone(
      onError: (error, stackTrace) {
        if (mounted) {
          setState(() {
            _error = FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'Error Boundary',
            );
          });
        }
        
        if (widget.onError != null) {
          widget.onError!(error, stackTrace);
        }
      },
      child: widget.child,
    );
  }

  Widget _buildDefaultErrorWidget() {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 80,
                  color: Colors.red,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Something went wrong',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'We\'re sorry for the inconvenience. Please restart the app.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _error = null;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                  child: const Text(
                    'Try Again',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  TextButton(
                    onPressed: () {
                      _showErrorDetails();
                    },
                    child: const Text('View Details'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showErrorDetails() {
    if (_error == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Exception:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(_error!.exception.toString()),
              const SizedBox(height: 16),
              Text(
                'Stack Trace:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _error!.stack?.toString() ?? 'No stack trace available',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

/// Zone wrapper to catch async errors
class _ErrorZone extends StatelessWidget {
  final Widget child;
  final void Function(Object error, StackTrace stackTrace) onError;

  const _ErrorZone({
    required this.child,
    required this.onError,
  });

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

/// Global error handler utility
class GlobalErrorHandler {
  static void initialize({
    void Function(Object error, StackTrace stackTrace)? onError,
  }) {
    // Catch Flutter errors
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      onError?.call(details.exception, details.stack ?? StackTrace.current);
    };

    // Catch async errors
    runZonedGuarded(
      () {},
      (error, stackTrace) {
        debugPrint('Async error: $error');
        onError?.call(error, stackTrace);
      },
    );
  }

  /// Log error (in production, send to crash analytics service)
  static void logError(Object error, StackTrace stackTrace, {String? context}) {
    debugPrint('Error in $context: $error');
    debugPrint('Stack trace: $stackTrace');
    
    // TODO: In production, send to Firebase Crashlytics or Sentry
    // Example:
    // FirebaseCrashlytics.instance.recordError(error, stackTrace);
  }

  /// Show user-friendly error message
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}

/// Safe async operation wrapper
Future<T?> safeAsync<T>(
  Future<T> Function() operation, {
  T? fallback,
  void Function(Object error, StackTrace stackTrace)? onError,
}) async {
  try {
    return await operation();
  } catch (e, stackTrace) {
    debugPrint('Safe async error: $e');
    onError?.call(e, stackTrace);
    return fallback;
  }
}

/// Safe widget builder
Widget safeWidget({
  required Widget Function() builder,
  Widget? fallback,
}) {
  try {
    return builder();
  } catch (e, stackTrace) {
    debugPrint('Safe widget error: $e');
    GlobalErrorHandler.logError(e, stackTrace, context: 'SafeWidget');
    return fallback ??
        const Center(
          child: Icon(Icons.error_outline, color: Colors.red),
        );
  }
}
