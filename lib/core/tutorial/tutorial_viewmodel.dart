import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TutorialState {
  final int currentStep;
  final bool isVisible;
  final bool hasCompleted;

  TutorialState({
    this.currentStep = 0,
    this.isVisible = false,
    this.hasCompleted = false,
  });

  TutorialState copyWith({
    int? currentStep,
    bool? isVisible,
    bool? hasCompleted,
  }) {
    return TutorialState(
      currentStep: currentStep ?? this.currentStep,
      isVisible: isVisible ?? this.isVisible,
      hasCompleted: hasCompleted ?? this.hasCompleted,
    );
  }
}

class TutorialViewModel extends StateNotifier<TutorialState> {
  static const _prefKey = 'tutorial_completed';

  TutorialViewModel() : super(TutorialState()) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_prefKey) ?? false;
    state = state.copyWith(hasCompleted: completed);
  }

  void startTour() {
    if (!state.hasCompleted) {
      state = state.copyWith(isVisible: true, currentStep: 0);
    }
  }

  void nextStep() {
    if (state.currentStep < 3) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    } else {
      completeTour();
    }
  }

  void skipTour() {
    completeTour();
  }

  Future<void> completeTour() async {
    state = state.copyWith(isVisible: false, hasCompleted: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, true);
  }
  
  // For testing/debugging, reset the tour
  Future<void> resetTour() async {
    state = state.copyWith(isVisible: false, hasCompleted: false, currentStep: 0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, false);
  }
}

final tutorialProvider = StateNotifierProvider<TutorialViewModel, TutorialState>((ref) {
  return TutorialViewModel();
});
