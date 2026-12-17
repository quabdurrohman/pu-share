# uploads/data

Models, file picker abstraction, and repository for course material uploads. Nothing here imports Flutter widgets.

## Files
- `upload_failure.dart`: `UploadFailure` exception with a user-facing error message
- `upload_file_picker.dart`: `PickedUploadFile`, `UploadFilePicker` interface, and `DeviceUploadFilePicker` using `file_picker`
- `upload_item.dart`: `UploadItem` model, `UploadStatus` enum (`accepted`/`pending`/`rejected`), and `UploadCatalog` options
- `upload_repository.dart`: `UploadRepository` interface and `InMemoryUploadRepository` seeded with sample uploads

## Flow
`DeviceUploadFilePicker` picks a file → `UploadRepository.submitUpload` stores an `UploadItem` as pending → `UploadRepository.fetchMyUploads` returns owned items for `MyUploadsBloc`.
