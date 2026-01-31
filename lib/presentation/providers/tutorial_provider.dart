import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/data/services/tutorial_service.dart';

/// Provider for tutorial service instance
final tutorialServiceProvider = Provider<TutorialService>((ref) {
  throw UnimplementedError('tutorialServiceProvider must be overridden');
});

/// Provider to check if tutorial has been completed
final hasCompletedTutorialProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(tutorialServiceProvider);
  return await service.hasCompletedTutorial();
});

/// State notifier for tutorial flow
class TutorialNotifier extends StateNotifier<int> {
  final TutorialService _service;

  TutorialNotifier(this._service) : super(-1); // -1 means not started

  /// Start the tutorial
  void startTutorial() {
    state = 0; // Start at step 0
  }

  /// Go to next step
  void nextStep(int totalSteps) {
    if (state < totalSteps - 1) {
      state++;
    } else {
      // Tutorial completed
      completeTutorial();
    }
  }

  /// Skip tutorial
  Future<void> skipTutorial() async {
    await _service.setDismissedAtStep(state);
    await _service.completeTutorial();
    state = -1; // Hide tutorial
  }

  /// Complete tutorial
  Future<void> completeTutorial() async {
    await _service.completeTutorial();
    state = -1; // Hide tutorial
  }

  /// Reset tutorial (for restarting from settings)
  Future<void> resetTutorial() async {
    await _service.resetTutorial();
    state = -1;
  }
}

/// Provider for tutorial state
final tutorialProvider = StateNotifierProvider<TutorialNotifier, int>((ref) {
  final service = ref.watch(tutorialServiceProvider);
  return TutorialNotifier(service);
});
