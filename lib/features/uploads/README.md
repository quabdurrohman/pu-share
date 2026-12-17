# uploads

Course material upload feature owned by Adxamjon Raimov.

## Subfolders
- `data/`: `UploadItem` model, error types, `file_picker` wrapper, and repository
- `bloc/`: `UploadFormBloc`, `MyUploadsBloc`, and field/file validators
- `presentation/`: `UploadScreen`, `MyUploadsScreen`, and status/card widgets

## Flow
`UploadScreen` → `UploadFormBloc` → `UploadFilePicker` / `UploadRepository` → `MyUploadsBloc` → `MyUploadsScreen`

## Uses
- `core/router/` (`AppRoutes`)
- `core/widgets/` (`AppDrawer`)
