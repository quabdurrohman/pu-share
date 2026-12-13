/// An error from the auth repository, with a message ready to show to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  /// Turns a Firebase Auth error code into a message a student understands.
  factory AuthFailure.fromCode(String code) {
    switch (code) {
      case 'invalid-email':
        return const AuthFailure('This email address is not valid.');
      case 'user-disabled':
        return const AuthFailure('This account has been disabled.');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthFailure('Wrong email or password.');
      case 'email-already-in-use':
        return const AuthFailure('An account with this email already exists.');
      case 'weak-password':
        return const AuthFailure('The password is too weak.');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Please try again later.');
      case 'network-request-failed':
        return const AuthFailure('No internet connection. Check it and try again.');
      default:
        return const AuthFailure('Something went wrong. Please try again.');
    }
  }

  @override
  String toString() => 'AuthFailure: $message';
}
