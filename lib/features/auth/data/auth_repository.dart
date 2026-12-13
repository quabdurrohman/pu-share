import 'app_user.dart';

/// Everything the app can do with the user's account.
///
/// The Bloc depends on this interface, not on Firebase, so tests can pass in
/// a fake repository.
abstract class AuthRepository {
  /// Emits the current user when listened to, then again on every login,
  /// logout or profile change. Emits `null` when nobody is logged in.
  Stream<AppUser?> get user;

  /// The login token saved on this device, or `null` if nobody is logged in.
  /// The shared API client sends it with requests.
  Future<String?> get savedToken;

  /// Throws [AuthFailure] if the email or password is wrong.
  Future<void> logIn({required String email, required String password});

  /// Creates an account and logs the new user in.
  /// Throws [AuthFailure] if the account cannot be created.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> logOut();
}
