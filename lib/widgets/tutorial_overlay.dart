import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/tutorial/tutorial_viewmodel.dart';
import '../core/tutorial/tutorial_keys.dart';

class TutorialOverlay extends ConsumerWidget {
  final Widget child;

  const TutorialOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tutorialState = ref.watch(tutorialProvider);
    
    return Stack(
      children: [
        child,
        if (tutorialState.isVisible)
          _TutorialScreen(
            step: tutorialState.currentStep,
            onNext: () => ref.read(tutorialProvider.notifier).nextStep(),
            onSkip: () => ref.read(tutorialProvider.notifier).skipTour(),
          ),
      ],
    );
  }
}

class _TutorialScreen extends StatefulWidget {
  final int step;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const _TutorialScreen({
    required this.step,
    required this.onNext,
    required this.onSkip,
  });

  @override
  State<_TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<_TutorialScreen> {
  final List<Map<String, dynamic>> _steps = [
    {
      'key': TutorialKeys.sidebarKey,
      'title': 'Main Navigation',
      'description': 'Quickly switch between POS, Inventory, Staff, and Analytics modules from the sidebar.',
      'align': Alignment.centerLeft,
    },
    {
      'key': TutorialKeys.dashboardStatsKey,
      'title': 'Daily Performance',
      'description': 'Track your total revenue, orders, and active tables in real-time right here.',
      'align': Alignment.topCenter,
    },
    {
      'key': TutorialKeys.quickActionsKey,
      'title': 'Quick Actions',
      'description': 'Instantly launch the POS system or manage tables. Everything is just one tap away.',
      'align': Alignment.bottomCenter,
    },
    {
      'key': TutorialKeys.settingsKey,
      'title': 'Customize & Setup',
      'description': 'Configure your thermal printers and personalize the app with "Glassy" aesthetics.',
      'align': Alignment.bottomRight,
    },
  ];

  Rect? _getRect(GlobalKey key) {
    final renderObject = key.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    
    final offset = renderObject.localToGlobal(Offset.zero);
    return offset & renderObject.size;
  }

  @override
  void initState() {
    super.initState();
    // Re-trigger build once layout is finished to ensure GlobalKeys have valid sizes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final stepData = _steps[widget.step];
    final targetKey = stepData['key'] as GlobalKey;
    final targetRect = _getRect(targetKey);
    final theme = Theme.of(context);

    // If still waiting for layout, show an empty overlay for one frame
    if (targetRect == null) {
      return const SizedBox.shrink();
    }

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Dimmed Background with Hole
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.75),
              BlendMode.srcOut,
            ),
            child: Stack(
              children: [
                 Container(color: Colors.black.withOpacity(0.01)), // Background
                 Positioned.fromRect(
                   rect: targetRect.inflate(12),
                   child: Container(
                     decoration: BoxDecoration(
                       color: Colors.black,
                       borderRadius: BorderRadius.circular(16),
                     ),
                   ),
                 ),
              ],
            ),
          ),

          // Glassy Info Card
          _buildInfoCard(context, targetRect, stepData, theme),

          // Skip Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            right: 20,
            child: TextButton(
              onPressed: widget.onSkip,
              child: Text(
                'SKIP TOUR',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 500.ms),
    );
  }

  Widget _buildInfoCard(BuildContext context, Rect targetRect, Map<String, dynamic> data, ThemeData theme) {
    final size = MediaQuery.of(context).size;
    
    // Simple logic to position card
    double? top, left, right, bottom;
    if (targetRect.center.dy > size.height / 2) {
      bottom = size.height - targetRect.top + 20;
    } else {
      top = targetRect.bottom + 20;
    }

    if (targetRect.center.dx > size.width / 2) {
      right = size.width - targetRect.right;
    } else {
      left = targetRect.left;
    }

    // Constraints to keep card on screen
    left = left?.clamp(20, size.width - 320);
    right = right?.clamp(20, size.width - 320);

    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withOpacity(0.9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['title'],
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    data['description'],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Step ${widget.step + 1} of 4',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface.withOpacity(0.4),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: widget.onNext,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(widget.step == 3 ? 'FINISH' : 'NEXT'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ).animate().scale(delay: 200.ms, begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack),
    );
  }
}
