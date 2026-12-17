# test/features/uploads

Unit, Bloc, and widget tests for the `uploads` feature.

## Files
- `upload_blocs_test.dart`: tests `UploadFormBloc` and `MyUploadsBloc` across success, empty, delete, and failure states
- `upload_validators_test.dart`: unit tests for upload form field and file validation rules
- `uploads_screens_test.dart`: widget tests for `UploadScreen` validation/submission and `MyUploadsScreen` tabs, retry, and empty states

## Flow
Uses in-memory fakes for `UploadRepository` and `UploadFilePicker` so tests run offline without platform plugins.

## Uses
- `lib/features/uploads/`
