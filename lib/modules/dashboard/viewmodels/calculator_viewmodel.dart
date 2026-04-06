import 'package:flutter_riverpod/flutter_riverpod.dart';

class CalculatorState {
  final bool isVisible;

  CalculatorState({this.isVisible = false});

  CalculatorState copyWith({bool? isVisible}) {
    return CalculatorState(
      isVisible: isVisible ?? this.isVisible,
    );
  }
}

class CalculatorNotifier extends StateNotifier<CalculatorState> {
  CalculatorNotifier() : super(CalculatorState());

  void toggle() {
    state = state.copyWith(isVisible: !state.isVisible);
  }

  void show() {
    state = state.copyWith(isVisible: true);
  }

  void hide() {
    state = state.copyWith(isVisible: false);
  }
}

final globalCalculatorProvider = StateNotifierProvider<CalculatorNotifier, CalculatorState>((ref) {
  return CalculatorNotifier();
});
