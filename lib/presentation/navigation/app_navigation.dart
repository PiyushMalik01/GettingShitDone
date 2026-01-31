import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/presentation/screens/home/home_screen.dart';
import 'package:wolf/presentation/screens/trades/trades_timeline_screen.dart';
import 'package:wolf/presentation/screens/trades/add_trade_screen.dart';
import 'package:wolf/presentation/screens/analytics/analytics_screen.dart';
import 'package:wolf/presentation/screens/settings/settings_screen.dart';
import 'package:wolf/presentation/widgets/tutorial_overlay.dart';
import 'package:wolf/presentation/providers/tutorial_provider.dart';

/// Main navigation widget with bottom navigation bar
class AppNavigation extends ConsumerStatefulWidget {
  const AppNavigation({super.key});

  @override
  ConsumerState<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends ConsumerState<AppNavigation> {
  int _currentIndex = 0;

  // GlobalKey for FAB - the only widget we directly control
  final GlobalKey addTradeKey = GlobalKey();

  final List<Widget> _screens = const [
    HomeScreen(),
    TradesTimelineScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _startTutorialIfNeeded();
  }

  void _startTutorialIfNeeded() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      
      final hasCompleted = await ref.read(hasCompletedTutorialProvider.future);
      if (!hasCompleted && mounted) {
        // Delay to ensure FAB is fully rendered and laid out
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) {
          ref.read(tutorialProvider.notifier).startTutorial();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tutorialSteps = [
      TutorialStep(
        title: 'Welcome! 👋',
        description: 'Track your trades, analyze performance, and become a better trader.',
        type: TutorialStepType.dialog,
        icon: Icons.trending_up_rounded,
      ),
      TutorialStep(
        title: 'Add Your First Trade',
        description: 'Tap the + button to log trades with entry price, exit price, and notes.',
        type: TutorialStepType.spotlight,
        targetKey: addTradeKey,
        alignment: TutorialAlignment.top,
      ),
    ];

    return TutorialOverlay(
      steps: tutorialSteps,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        floatingActionButton: FloatingActionButton(
          key: addTradeKey,
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AddTradeScreen(),
              ),
            );
          },
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          child: const Icon(Icons.add, size: 28),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_outlined),
              activeIcon: Icon(Icons.list),
              label: 'Trades',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
