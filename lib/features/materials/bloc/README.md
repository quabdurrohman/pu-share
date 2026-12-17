# materials/bloc

| File | Purpose |
|---|---|
| `materials_bloc.dart` | Loads accepted materials and applies filters |
| `materials_event.dart` | Events sent by the Home screen |
| `materials_state.dart` | Initial, loading, failure, loaded |
| `materials_filter.dart` | Academic year, study year and course selection |
| `material_detail_bloc.dart` | Loads one material by id |

Flow: `MaterialsRequested` leads to loading, then loaded or failure. Changing
academic or study year clears the selected course.

Uses: `../data`.
