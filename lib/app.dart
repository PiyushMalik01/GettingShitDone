import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/core/constants/app_constants.dart';
import 'package:wolf/core/theme/app_theme.dart';
import 'package:wolf/core/utils/error_handler.dart';
import 'package:wolf/presentation/screens/splash/splash_screen.dart';
import 'package:wolf/presentation/providers/theme_provider.dart';

/// Main app widget
class TradingTrackerApp extends ConsumerWidget {
  const TradingTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    
    return ErrorBoundary(
      onError: (error, stackTrace) {
        GlobalErrorHandler.logError(error, stackTrace, context: 'App Root');
      },
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const SplashScreen(),
      ),
    );
  }
}
