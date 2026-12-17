# materials

Lets a student browse course materials, filter them, and open one.

| Folder | Contents |
|---|---|
| `data/` | Model and repository |
| `bloc/` | Filtering and loading logic |
| `presentation/` | Home and Material detail screens |

Flow: screen sends an event, the Bloc calls the repository and emits a state,
the screen redraws.

Uses: `core/router`, `core/widgets`.
