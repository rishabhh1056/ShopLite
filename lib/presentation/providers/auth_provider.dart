import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/auth_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/cart_repository_impl.dart';
import '../../injection_container.dart' as di;

// Auth State
class AuthState {
  final AuthModel? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    AuthModel? user,
    bool? isLoading,
    String? error,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Auth Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final CartRepository _cartRepository;

  AuthNotifier(this._authRepository, this._cartRepository)
      : super(const AuthState()) {
    // checkAuthStatus();
  }

  // Future<void> checkAuthStatus() async {
  //   final result = await _authRepository.getCurrentUser();
  //   result.fold(
  //     (failure) {
  //       // No saved user, keep state as unauthenticated
  //     },
  //     (user) {
  //       state = state.copyWith(user: user);
  //     },
  //   );
  // }

  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await _authRepository.login(username, password);

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (user) {
        state = state.copyWith(user: user, isLoading: false);
      },
    );
  }

  Future<void> logout() async {
    await _authRepository.logout();
    await _cartRepository.clearCart();
    state = state.copyWith(clearUser: true);
  }
}

// Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    di.sl<AuthRepository>(),
    di.sl<CartRepository>(),
  );
});

