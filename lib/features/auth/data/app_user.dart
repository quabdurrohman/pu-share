import 'package:equatable/equatable.dart';

/// The signed-in student, as the rest of the app sees them.
///
/// Screens and Blocs use this instead of Firebase's `User`, so only the
/// repository knows that Firebase is behind the login.
class AppUser extends Equatable {
  const AppUser({required this.id, required this.email, this.displayName});

  final String id;
  final String email;
  final String? displayName;

  /// The name to show in the UI: the display name, or the email if none is set.
  String get name {
    final value = displayName?.trim();
    return value == null || value.isEmpty ? email : value;
  }

  @override
  List<Object?> get props => [id, email, displayName];
}
