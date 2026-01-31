import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/onboarding_provider.dart';
import '../../../app.dart';

/// Onboarding flow - 4 screens focused on value and clarity
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // User preferences
  String? _selectedMarket;
  String? _selectedFrequency;
  String? _selectedExperience;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    // Save preferences via onboarding provider
    await ref
        .read(onboardingProvider.notifier)
        .savePreferences(
          primaryMarket: _selectedMarket,
          tradingFrequency: _selectedFrequency,
          experienceLevel: _selectedExperience,
        );

    // Also update the userTradingPreferencesProvider so profile reflects changes
    if (_selectedMarket != null) {
      await ref
          .read(userTradingPreferencesProvider.notifier)
          .setPrimaryMarket(_selectedMarket!);
    }
    if (_selectedFrequency != null) {
      await ref
          .read(userTradingPreferencesProvider.notifier)
          .setTradingFrequency(_selectedFrequency!);
    }
    if (_selectedExperience != null) {
      await ref
          .read(userTradingPreferencesProvider.notifier)
          .setExperienceLevel(_selectedExperience!);
    }

    // Mark as completed
    await ref.read(onboardingProvider.notifier).completeOnboarding();

    if (mounted) {
      // Navigate to main app
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const TradingTrackerApp()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with skip button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _skipOnboarding,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.white60 : Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Page view
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  _buildScreen1CoreValue(isDark),
                  _buildScreen2HowItHelps(isDark),
                  _buildScreen3PersonalContext(isDark),
                  _buildScreen4FirstAction(isDark),
                ],
              ),
            ),

            // Progress dots
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? (isDark ? Colors.white : Colors.black87)
                          : (isDark ? Colors.white30 : Colors.black26),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),

            // Next button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : Colors.black87,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _currentPage == 3 ? 'Get Started' : 'Continue',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Screen 1: Core Value - Why journaling matters
  Widget _buildScreen1CoreValue(bool isDark) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.loop,
                size: 32,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 40),

            // Headline
            Text(
              'Most trading losses come from repeated behavior, not bad strategy.',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                height: 1.3,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 24),

            // Supporting text
            Text(
              'Without awareness, the same mistakes happen over and over.',
              style: TextStyle(
                fontSize: 18,
                height: 1.5,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Screen 2: How It Helps - The journaling flow
  Widget _buildScreen2HowItHelps(bool isDark) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Headline
            Text(
              'Journaling creates clarity',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),

            // Flow diagram
            _buildFlowStep(
              isDark,
              icon: Icons.receipt_long,
              label: 'Trade',
              isLast: false,
            ),
            _buildFlowArrow(isDark),
            _buildFlowStep(
              isDark,
              icon: Icons.edit_note,
              label: 'Reflection',
              isLast: false,
            ),
            _buildFlowArrow(isDark),
            _buildFlowStep(
              isDark,
              icon: Icons.insights,
              label: 'Pattern',
              isLast: false,
            ),
            _buildFlowArrow(isDark),
            _buildFlowStep(
              isDark,
              icon: Icons.trending_up,
              label: 'Better Decisions',
              isLast: true,
            ),
            const SizedBox(height: 48),

            // Supporting text
            Text(
              'Each trade becomes a lesson when you write it down.',
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowStep(
    bool isDark, {
    required IconData icon,
    required String label,
    required bool isLast,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.1)
              : Colors.black.withOpacity(0.08),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: isDark ? Colors.white : Colors.black87),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowArrow(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Icon(
        Icons.arrow_downward,
        size: 24,
        color: isDark ? Colors.white30 : Colors.black26,
      ),
    );
  }

  /// Screen 3: Personal Context - Optional setup
  Widget _buildScreen3PersonalContext(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),

          // Headline
          Text(
            'Help us personalize your experience',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              height: 1.3,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 12),

          // Subheadline
          Text(
            'These are optional and can be changed later.',
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          const SizedBox(height: 40),

          // Question 1: Primary Market
          _buildQuestion(
            isDark,
            question: 'Primary market you trade',
            options: ['Stocks', 'Options', 'Futures', 'Forex', 'Crypto'],
            selectedValue: _selectedMarket,
            onSelect: (value) => setState(() => _selectedMarket = value),
          ),
          const SizedBox(height: 32),

          // Question 2: Trading Frequency
          _buildQuestion(
            isDark,
            question: 'How often do you trade?',
            options: ['Daily', 'Few times a week', 'Weekly', 'Monthly'],
            selectedValue: _selectedFrequency,
            onSelect: (value) => setState(() => _selectedFrequency = value),
          ),
          const SizedBox(height: 32),

          // Question 3: Experience Level
          _buildQuestion(
            isDark,
            question: 'Trading experience',
            options: ['Beginner', 'Intermediate', 'Advanced', 'Professional'],
            selectedValue: _selectedExperience,
            onSelect: (value) => setState(() => _selectedExperience = value),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildQuestion(
    bool isDark, {
    required String question,
    required List<String> options,
    required String? selectedValue,
    required ValueChanged<String> onSelect,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onSelect(option),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark ? Colors.white : Colors.black87)
                      : (isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.black.withOpacity(0.03)),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : (isDark
                              ? Colors.white.withOpacity(0.2)
                              : Colors.black.withOpacity(0.1)),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? (isDark ? Colors.black : Colors.white)
                        : (isDark ? Colors.white70 : Colors.black54),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Screen 4: First Action - Momentum
  Widget _buildScreen4FirstAction(bool isDark) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.edit_document,
                size: 32,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 40),

            // Headline
            Text(
              'Your journal starts with one honest trade.',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                height: 1.3,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 24),

            // Supporting text
            Text(
              'Log what happened, how you felt, and what you learned. Every trade is progress.',
              style: TextStyle(
                fontSize: 18,
                height: 1.5,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
