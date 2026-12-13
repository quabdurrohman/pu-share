import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/app_user.dart';
import '../data/auth_failure.dart';
import '../data/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Holds who is logged in and runs login, sign up and logout.
///
/// The repository's user stream is the single source of truth: after a
/// successful login the stream emits the user and this Bloc becomes
/// [AuthStatus.authenticated]. The login handler itself only manages
/// [AuthState.isSubmitting] and [AuthState.errorMessage].
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthRepository authRepository})
      : _repository = authRepository,
        super(const AuthState()) {
    on<AuthSubscriptionRequested>(_onSubscriptionRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthErrorDismissed>(_onErrorDismissed);
  }

  final AuthRepository _repository;

  Future<void> _onSubscriptionRequested(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) {
    return emit.forEach<AppUser?>(
      _repository.user,
      onData: (user) => state.copyWith(
        status: user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated,
        user: () => user,
      ),
      onError: (_, _) => state.copyWith(
        status: AuthStatus.unauthenticated,
        user: () => null,
      ),
    );
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) {
    return _submit(
      emit,
      () => _repository.logIn(email: event.email, password: event.password),
    );
  }

  Future<void> _onSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) {
    return _submit(
      emit,
      () => _repository.signUp(
        name: event.name,
        email: event.email,
        password: event.password,
      ),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) {
    return _submit(emit, _repository.logOut);
  }

  void _onErrorDismissed(AuthErrorDismissed event, Emitter<AuthState> emit) {
    emit(state.copyWith(errorMessage: () => null));
  }

  /// Runs one request: shows progress, then clears it or shows the error.
  Future<void> _submit(Emitter<AuthState> emit, Future<void> Function() request) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: () => null));
    try {
      await request();
      emit(state.copyWith(isSubmitting: false));
    } on AuthFailure catch (failure) {
      emit(state.copyWith(isSubmitting: false, errorMessage: () => failure.message));
    } catch (_) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: () => 'Something went wrong. Please try again.',
      ));
    }
  }
}
