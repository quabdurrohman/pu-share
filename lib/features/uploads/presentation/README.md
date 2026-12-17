# uploads/presentation

UI screens for submitting new course materials and browsing uploaded items by status.

## Files
- `my_uploads_screen.dart`: `MyUploadsScreen` with `Accepted`, `Pending`, and `Rejected` tabs plus loading, empty, and error-with-Retry states
- `upload_screen.dart`: `UploadScreen` with validated metadata fields, file picker card, and upload submission feedback
- `widgets/`: reusable card and status badge widgets

## Flow
Screens dispatch events to `UploadFormBloc` or `MyUploadsBloc` and rebuild from emitted states; navigation uses `AppRoutes`.

## Uses
- `uploads/bloc/`
- `uploads/data/`
- `core/router/`
- `core/widgets/`
