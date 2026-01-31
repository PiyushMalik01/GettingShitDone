import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/presentation/providers/tutorial_provider.dart';

/// Tutorial step types
enum TutorialStepType {
  spotlight,  // Highlights specific widget
  dialog,     // Shows full-screen intro dialog
}

enum TutorialAlignment {
  top,
  bottom,
  left,
  right,
  center,
}

/// Tutorial step configuration
class TutorialStep {
  final String title;
  final String description;
  final TutorialStepType type;
  final GlobalKey? targetKey;
  final TutorialAlignment alignment;
  final IconData? icon;
  final double? customArrowOffset;

  TutorialStep({
    required this.title,
    required this.description,
    this.type = TutorialStepType.spotlight,
    this.targetKey,
    this.alignment = TutorialAlignment.bottom,
    this.icon,
    this.customArrowOffset,
  });
}

/// Main tutorial overlay widget - Clean and minimal design
class TutorialOverlay extends ConsumerStatefulWidget {
  final List<TutorialStep> steps;
  final Widget child;

  const TutorialOverlay({
    super.key,
    required this.steps,
    required this.child,
  });

  @override
  ConsumerState<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends ConsumerState<TutorialOverlay>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _dialogShowing = false;
  int _lastDialogStep = -1;

  @override
  void initState() {
    super.initState();
    
    // Subtle pulse for spotlight
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = ref.watch(tutorialProvider);

    if (currentStep != _lastDialogStep) {
      _dialogShowing = false;
      _lastDialogStep = currentStep;
    }

    return Stack(
      children: [
        widget.child,
        if (currentStep >= 0 && currentStep < widget.steps.length)
          _buildTutorialLayer(context, currentStep),
      ],
    );
  }

  Widget _buildTutorialLayer(BuildContext context, int currentStep) {
    final step = widget.steps[currentStep];

    if (step.type == TutorialStepType.dialog) {
      if (!_dialogShowing) {
        _dialogShowing = true;
        Future.microtask(() {
          if (mounted && _dialogShowing) {
            _showWelcomeDialog(context, step, currentStep);
          }
        });
      }
      return const SizedBox.shrink();
    }

    if (step.targetKey == null) return const SizedBox.shrink();

    final targetBox = _getTargetBox(step.targetKey!);
    if (targetBox == null) return const SizedBox.shrink();

    return Positioned.fill(
      child: _MinimalSpotlight(
        step: step,
        currentStep: currentStep,
        totalSteps: widget.steps.length,
        pulseAnimation: _pulseAnimation,
        onSkip: () => ref.read(tutorialProvider.notifier).skipTutorial(),
        onNext: () => ref.read(tutorialProvider.notifier).nextStep(widget.steps.length),
      ),
    );
  }

  RenderBox? _getTargetBox(GlobalKey? key) {
    if (key == null) return null;
    final context = key.currentContext;
    if (context == null) return null;
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize || !renderBox.attached) return null;
    return renderBox;
  }

  void _showWelcomeDialog(BuildContext context, TutorialStep step, int currentStep) {
    final totalSteps = widget.steps.length;
    final isLast = currentStep == totalSteps - 1;
    
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.9),
      transitionDuration: const Duration(milliseconds: 400),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return _WelcomeDialogContent(
          step: step,
          currentStep: currentStep,
          totalSteps: totalSteps,
          isLast: isLast,
          onSkip: () {
            Navigator.of(context).pop();
            ref.read(tutorialProvider.notifier).skipTutorial();
          },
          onNext: () {
            Navigator.of(context).pop();
            ref.read(tutorialProvider.notifier).nextStep(totalSteps);
          },
        );
      },
    );
  }
}

/// Beautiful welcome dialog with glassmorphism
class _WelcomeDialogContent extends StatelessWidget {
  final TutorialStep step;
  final int currentStep;
  final int totalSteps;
  final bool isLast;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const _WelcomeDialogContent({
    required this.step,
    required this.currentStep,
    required this.totalSteps,
    required this.isLast,
    required this.onSkip,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          width: size.width * 0.88,
          constraints: const BoxConstraints(maxWidth: 400),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.15),
                      Colors.white.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Icon
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          step.icon ?? (currentStep == 0 ? Icons.waving_hand_rounded : Icons.touch_app_rounded),
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 28),
                      
                      // Title
                      Text(
                        step.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.5,
                          height: 1.2,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Description
                      Text(
                        step.description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withOpacity(0.75),
                          height: 1.6,
                          letterSpacing: 0.1,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Progress dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(totalSteps, (i) {
                          final isActive = i == currentStep;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isActive ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isActive 
                                  ? Colors.white 
                                  : Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 32),
                      
                      // Buttons
                      Row(
                        children: [
                          // Skip
                          Expanded(
                            child: TextButton(
                              onPressed: onSkip,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                'Skip',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withOpacity(0.6),
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Continue
                          Expanded(
                            flex: 2,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.4),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: onNext,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      isLast ? 'Get Started' : 'Continue',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                    if (!isLast) ...[
                                      const SizedBox(width: 8),
                                      const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Minimal spotlight with floating tooltip
class _MinimalSpotlight extends StatefulWidget {
  final TutorialStep step;
  final int currentStep;
  final int totalSteps;
  final Animation<double> pulseAnimation;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const _MinimalSpotlight({
    required this.step,
    required this.currentStep,
    required this.totalSteps,
    required this.pulseAnimation,
    required this.onSkip,
    required this.onNext,
  });

  @override
  State<_MinimalSpotlight> createState() => _MinimalSpotlightState();
}

class _MinimalSpotlightState extends State<_MinimalSpotlight>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _scaleAnim = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return FadeTransition(
      opacity: _fadeAnim,
      child: Stack(
        children: [
          // Dark overlay with cutout
          CustomPaint(
            size: screenSize,
            painter: _CleanSpotlightPainter(
              targetKey: widget.step.targetKey!,
              pulseAnimation: widget.pulseAnimation,
            ),
          ),
          
          // Floating tooltip
          _buildFloatingTooltip(context, screenSize),
        ],
      ),
    );
  }

  Widget _buildFloatingTooltip(BuildContext context, Size screenSize) {
    final targetBox = _getTargetBox(widget.step.targetKey!);
    if (targetBox == null) return const SizedBox.shrink();

    final targetPos = targetBox.localToGlobal(Offset.zero);
    final targetSize = targetBox.size;
    final targetCenterY = targetPos.dy + targetSize.height / 2;
    
    // For FAB at bottom (when target is in bottom 30% of screen), center the tooltip
    final isBottomButton = targetCenterY > screenSize.height * 0.7;
    
    double top;
    if (isBottomButton || widget.step.alignment == TutorialAlignment.center) {
      // Center vertically, accounting for bottom nav and FAB
      top = screenSize.height * 0.35;
    } else {
      // Position tooltip above or below based on target location
      final showBelow = targetCenterY < screenSize.height * 0.4;
      if (showBelow) {
        top = targetPos.dy + targetSize.height + 24;
      } else {
        top = targetPos.dy - 200;
      }
      // Keep within screen bounds
      top = top.clamp(80.0, screenSize.height - 280);
    }

    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (context, child) {
        return Positioned(
          left: 20,
          right: 20,
          top: top,
          child: Transform.scale(
            scale: _scaleAnim.value,
            child: child,
          ),
        );
      },
      child: _FloatingTooltipCard(
        step: widget.step,
        currentStep: widget.currentStep,
        totalSteps: widget.totalSteps,
        onSkip: widget.onSkip,
        onNext: widget.onNext,
      ),
    );
  }

  RenderBox? _getTargetBox(GlobalKey key) {
    final context = key.currentContext;
    if (context == null) return null;
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize || !renderBox.attached) return null;
    return renderBox;
  }
}

/// Clean floating tooltip card
class _FloatingTooltipCard extends StatelessWidget {
  final TutorialStep step;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  const _FloatingTooltipCard({
    required this.step,
    required this.currentStep,
    required this.totalSteps,
    required this.onSkip,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isLast = currentStep == totalSteps - 1;
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.18),
                Colors.white.withOpacity(0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.25),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  // Step badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${currentStep + 1} of $totalSteps',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Close button
                  GestureDetector(
                    onTap: onSkip,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Title
              Text(
                step.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.3,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 10),
              
              // Description
              Text(
                step.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.75),
                  height: 1.5,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 24),
              
              // Action button
              SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isLast ? 'Done' : 'Got it',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        if (!isLast) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Clean spotlight painter with smooth cutout
class _CleanSpotlightPainter extends CustomPainter {
  final GlobalKey targetKey;
  final Animation<double> pulseAnimation;

  _CleanSpotlightPainter({
    required this.targetKey,
    required this.pulseAnimation,
  }) : super(repaint: pulseAnimation);

  @override
  void paint(Canvas canvas, Size size) {
    if (!size.isFinite || size.width <= 0 || size.height <= 0) return;

    try {
      final context = targetKey.currentContext;
      if (context == null) return;

      final renderBox = context.findRenderObject() as RenderBox?;
      if (renderBox == null || !renderBox.hasSize || !renderBox.attached) return;

      final position = renderBox.localToGlobal(Offset.zero);
      final targetSize = renderBox.size;

      if (!targetSize.isFinite || targetSize.width <= 0 || targetSize.height <= 0) return;

      // Animated padding
      final basePadding = 12.0;
      final pulsePadding = 6.0 * pulseAnimation.value;
      final padding = basePadding + pulsePadding;

      final spotlightRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          position.dx - padding,
          position.dy - padding,
          targetSize.width + (padding * 2),
          targetSize.height + (padding * 2),
        ),
        Radius.circular(20 + (4 * pulseAnimation.value)),
      );

      // Dark overlay
      final overlayPaint = Paint()..color = Colors.black.withOpacity(0.85);
      
      // Create cutout path
      final path = Path()
        ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
        ..addRRect(spotlightRect)
        ..fillType = PathFillType.evenOdd;

      canvas.drawPath(path, overlayPaint);

      // Outer glow ring
      final glowPaint = Paint()
        ..color = AppColors.primary.withOpacity(0.3 + (0.2 * pulseAnimation.value))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawRRect(spotlightRect, glowPaint);

      // Main border ring
      final borderPaint = Paint()
        ..color = Colors.white.withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawRRect(spotlightRect, borderPaint);

    } catch (_) {}
  }

  @override
  bool shouldRepaint(covariant _CleanSpotlightPainter oldDelegate) {
    return oldDelegate.targetKey != targetKey;
  }
}
