
enum AuthStatus { initial, loading , success, failure }

class AuthState {
  final AuthStatus authStatus;
  final String errorMessage;

  AuthState({this.authStatus = AuthStatus.initial, this.errorMessage = ''});

  AuthState copyWith({AuthStatus? authStatus, String? errorMessage}) {
    return AuthState(
      authStatus: authStatus ?? this.authStatus,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
