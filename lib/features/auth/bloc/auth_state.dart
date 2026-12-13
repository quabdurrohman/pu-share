part of 'auth_bloc.dart';

enum AuthStatus {
  /// App just started; we do not know yet whether someone is logged in.
  unknown,
  authenticated,
  unauthenticated,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final AuthStatus status;

  /// The logged-in user; `null` unless [status] is [AuthStatus.authenticated].
  final AppUser? user;

  /// True while a login, sign up or logout request is running.
  final bool isSubmitting;

  /// The last error to show to the user, or `null`.
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? Function()? user,
    bool? isSubmitting,
    String? Function()? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user != null ? user() : this.user,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, isSubmitting, errorMessage];
}
