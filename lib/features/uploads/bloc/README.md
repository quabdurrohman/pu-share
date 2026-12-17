# uploads/bloc

Business logic and validation for uploading materials and viewing upload moderation status.

## Files
- `my_uploads_bloc.dart`: loads user uploads, handles tab changes, and deletes pending/rejected uploads
- `my_uploads_event.dart`: events to load, switch status tabs, and delete an upload
- `my_uploads_state.dart`: `MyUploadsStatus` (`initial`/`loading`/`loaded`/`empty`/`failure`), items list, and per-tab helpers
- `upload_form_bloc.dart`: manages file selection, validation, and form submission
- `upload_form_event.dart`: events for picking/clearing a file, submitting, resetting, and dismissing errors
- `upload_form_state.dart`: form submission status, selected `PickedUploadFile`, and error state
- `upload_validators.dart`: pure validators for title, major, academic year, course, and file size/extension

## Flow
UI event → `UploadValidators` / `UploadFilePicker` / `UploadRepository` → emit loading, success, empty, or failure state.

## Uses
- `uploads/data/`
