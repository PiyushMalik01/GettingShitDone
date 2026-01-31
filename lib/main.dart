import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wolf/core/config/supabase_config.dart';
import 'package:wolf/data/services/notification_service.dart';
import 'package:wolf/data/services/preferences_service.dart';
import 'package:wolf/data/services/subscription_service.dart';
import 'package:wolf/data/services/onboarding_service.dart';
import 'package:wolf/data/services/tutorial_service.dart';
import 'package:wolf/data/services/in_app_purchase_service.dart';
import 'package:wolf/data/services/currency_api_service.dart';
import 'package:wolf/presentation/providers/theme_provider.dart';
import 'package:wolf/presentation/providers/subscription_provider.dart';
import 'package:wolf/presentation/providers/onboarding_provider.dart';
import 'package:wolf/presentation/providers/tutorial_provider.dart';
import 'package:wolf/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize Supabase
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
    debug: true, // Set to false in production
  );
  
  // Initialize SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  final preferencesService = PreferencesService(sharedPreferences);
  final subscriptionService = SubscriptionService(sharedPreferences);
  final onboardingService = OnboardingService(sharedPreferences);
  final tutorialService = TutorialService(sharedPreferences);
  
  // Initialize In-App Purchases
  await InAppPurchaseService.init();
  
  // Initialize Currency Service (load cached rates, fetch new if needed)
  await CurrencyApiService.init();
  CurrencyApiService.fetchLatestRates(); // Fetch in background, don't await
  
  // Initialize Notifications
  final notificationService = NotificationService();
  await notificationService.initialize();
  await notificationService.requestPermissions();
  
  // Schedule default notifications
  await notificationService.scheduleDailyReminder(hour: 20, minute: 0);
  
  runApp(
    ProviderScope(
      overrides: [
        preferencesServiceProvider.overrideWithValue(preferencesService),
        subscriptionServiceProvider.overrideWithValue(subscriptionService),
        onboardingServiceProvider.overrideWithValue(onboardingService),
        tutorialServiceProvider.overrideWithValue(tutorialService),
      ],
      child: const TradingTrackerApp(),
    ),
  );
}
