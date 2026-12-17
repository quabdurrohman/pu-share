# auth/bloc

Business logic for login state.

## Files
- `auth_bloc.dart`: handles the events and keeps `AuthState` in step with the repository's user stream
- `auth_event.dart`: subscription, login, sign up, logout and dismiss-error events
- `auth_state.dart`: `status` (unknown / authenticated / unauthenticated), `user`, `isSubmitting`, `errorMessage`
- `auth_validators.dart`: checks for the form fields (name, email, password, repeat password)

## Flow
Event → call `AuthRepository` → emit `isSubmitting` → emit success or `errorMessage`.
The logged-in user itself always comes from the repository's stream.

## Uses
- `auth/data/`
