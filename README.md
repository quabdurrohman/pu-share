# PUShare

A Flutter app for NUU students to find, upload and download course materials
by major, academic year and course.

**Team:** Strangers · SE202 Mobile Programming, Fall 2026

## Team
| Member | Role | Screens / features |
|---|---|---|
| Abduraxmon Qutbiddinov | Team lead, user flow, Downloads + AI | App shell, routing, side drawer, API client, Downloads, offline storage, AI material summary |
| Oyatillo Axadjonov | Materials | Home (filters), Material detail |
| Umar Toshqulov | Auth | Login, Sign up, Account, auth guard |
| Adxamjon Raimov | Uploads | Upload form, My uploads |

## Architecture
Feature-first, three layers per feature, using `flutter_bloc`:
- **data/**: models and repositories (API, local storage)
- **bloc/**: business logic; maps events to states
- **presentation/**: screens and widgets; send events, render states

```
lib/
├── core/router/        # go_router config and route names
└── features/
    ├── auth/           # data/ bloc/ presentation/
    ├── materials/
    ├── uploads/
    └── downloads/
```

## Run
```bash
flutter pub get
flutter run
```