import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../database/app_database.dart';
import '../../services/database_service.dart';
import 'auth_repository.dart';

class AuthState {
  final Employee? currentUser;
  final Cafe? currentCafe;
  final bool isInitialized;
  final bool isLoading;
  final String? errorMessage;

  AuthState({
    this.currentUser,
    this.currentCafe,
    this.isInitialized = false,
    this.isLoading = true,
    this.errorMessage,
  });

  bool get isAuthenticated => currentUser != null;
  bool get needsSetup => currentCafe == null || !currentCafe!.isSetupComplete;

  AuthState copyWith({
    Employee? currentUser,
    bool clearUser = false,
    Cafe? currentCafe,
    bool? isInitialized,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      currentUser: clearUser ? null : (currentUser ?? this.currentUser),
      currentCafe: currentCafe ?? this.currentCafe,
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;

  AuthNotifier(this._repo) : super(AuthState()) {
    _init();
  }

  Future<void> _init() async {
    final cafe = await _repo.getCafe();
    state = state.copyWith(
      currentCafe: cafe,
      isInitialized: true,
      isLoading: false,
    );
  }

  Future<bool> login(String pin) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final user = await _repo.verifyPin(pin);
    
    if (user != null) {
      state = state.copyWith(currentUser: user, isLoading: false);
      return true;
    } else {
      state = state.copyWith(isLoading: false, errorMessage: 'Invalid PIN');
      return false;
    }
  }

  void logout() {
    state = state.copyWith(clearUser: true);
  }

  Future<void> completeSetup(CafesTableCompanion cafe, EmployeesTableCompanion admin) async {
    state = state.copyWith(isLoading: true);
    await _repo.saveCafe(cafe);
    await _repo.createInitialAdmin(admin);
    final updatedCafe = await _repo.getCafe();
    state = state.copyWith(currentCafe: updatedCafe, isLoading: false);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return AuthRepositoryImpl(db);
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthNotifier(repo);
});
