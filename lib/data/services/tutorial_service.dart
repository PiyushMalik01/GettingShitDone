import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing tutorial completion state
class TutorialService {
  final SharedPreferences _prefs;

  static const String _hasCompletedTutorialKey = 'has_completed_tutorial';
  static const String _tutorialDismissedAtStepKey = 'tutorial_dismissed_at_step';

  TutorialService(this._prefs);

  /// Check if user has completed the tutorial
  Future<bool> hasCompletedTutorial() async {
    return _prefs.getBool(_hasCompletedTutorialKey) ?? false;
  }

  /// Mark tutorial as completed
  Future<void> completeTutorial() async {
    await _prefs.setBool(_hasCompletedTutorialKey, true);
  }

  /// Get the step at which tutorial was dismissed (if any)
  Future<int?> getDismissedAtStep() async {
    return _prefs.getInt(_tutorialDismissedAtStepKey);
  }

  /// Record the step at which tutorial was dismissed
  Future<void> setDismissedAtStep(int step) async {
    await _prefs.setInt(_tutorialDismissedAtStepKey, step);
  }

  /// Reset tutorial state (for re-triggering from settings)
  Future<void> resetTutorial() async {
    await _prefs.remove(_hasCompletedTutorialKey);
    await _prefs.remove(_tutorialDismissedAtStepKey);
  }
}
