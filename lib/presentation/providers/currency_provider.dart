import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/data/services/preferences_service.dart';
import 'package:wolf/presentation/providers/theme_provider.dart';

/// Provider for user's preferred currency
final preferredCurrencyProvider = StateNotifierProvider<PreferredCurrencyNotifier, String>((ref) {
  final prefsService = ref.watch(preferencesServiceProvider);
  return PreferredCurrencyNotifier(prefsService);
});

/// Notifier for managing preferred currency
class PreferredCurrencyNotifier extends StateNotifier<String> {
  final PreferencesService _prefsService;

  PreferredCurrencyNotifier(this._prefsService) : super(_prefsService.getCurrency());

  Future<void> setCurrency(String currency) async {
    state = currency;
    await _prefsService.saveCurrency(currency);
  }
}
