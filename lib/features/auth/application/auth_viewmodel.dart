import 'package:nhost_graphql/features/auth/application/auth_state.dart';
import 'package:nhost_graphql/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

final authProvider = StateNotifierProvider<AuthViewmodel, AuthState>(
  (_) => AuthViewmodel(),
);

class AuthViewmodel extends StateNotifier<AuthState> {
  final AuthRepository repository = GetIt.I<AuthRepository>();

  AuthViewmodel() : super(AuthState());

  Future<void> login(String email, String password) async {
    if (state.authStatus == AuthStatus.loading) return;

    state = state.copyWith(authStatus: AuthStatus.loading);
    try {
      final response = await repository.login(email: email, password: password);

      response.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            authStatus: AuthStatus.failure,
          );
        },
        (userModel) {
          state = state.copyWith(authStatus: AuthStatus.success);
        },
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        authStatus: AuthStatus.failure,
      );
    }
  }

  Future<void> signup(
    String email,
    String password,
    String userName,
    // int age,
  ) async {
    if (state.authStatus == AuthStatus.loading) return;

    state = state.copyWith(authStatus: AuthStatus.loading);
    try {
      final response = await repository.signUp(
        email: email,
        password: password,
        userName: userName,
      );

      response.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            authStatus: AuthStatus.failure,
          );
        },
        (userModel) {
          state = state.copyWith(authStatus: AuthStatus.success);
        },
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        authStatus: AuthStatus.failure,
      );
    }
  }
}
