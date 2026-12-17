import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/router/app_routes.dart';
import '../bloc/auth_bloc.dart';

/// Decides where go_router should send the user, based on the login state.
abstract final class AuthGuard {
  static const _publicPaths = {AppRoutes.login, AppRoutes.signup};

  /// Returns the path to redirect to, or `null` to stay on [location].
  ///
  /// - Logged out on a private screen: go to Login.
  /// - Logged in on Login or Sign up: go to Home.
  /// - While the app is still checking the saved login: stay where we are.
  static String? redirect(AuthState auth, String location) {
    if (auth.status == AuthStatus.unknown) return null;

    final onPublicPage = _publicPaths.contains(location);
    if (!auth.isAuthenticated && !onPublicPage) return AppRoutes.login;
    if (auth.isAuthenticated && onPublicPage) return AppRoutes.home;
    return null;
  }
}

/// Tells go_router to run its redirect again whenever the user logs in or out.
class AuthRefreshListenable extends ChangeNotifier {
  AuthRefreshListenable(Stream<AuthState> authStates) {
    _subscription = authStates
        .map((state) => state.status)
        .distinct()
        .listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthStatus> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
