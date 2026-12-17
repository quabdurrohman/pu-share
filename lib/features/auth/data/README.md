# auth/data

Talks to Firebase Authentication and local storage. Nothing here imports Flutter widgets.

## Files
- `app_user.dart`: the logged-in user (id, email, display name), independent of Firebase
- `auth_failure.dart`: an error with a user-friendly message, built from Firebase error codes
- `auth_repository.dart`: interface for login, sign up, logout and the user stream
- `firebase_auth_repository.dart`: implementation with `firebase_auth`; saves the token on every user change
- `token_storage.dart`: saves the login token in `shared_preferences`

## Flow
`FirebaseAuth.userChanges()` → save or clear token → convert to `AppUser` → `AuthBloc`
