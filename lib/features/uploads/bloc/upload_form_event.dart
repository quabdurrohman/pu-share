part of 'upload_form_bloc.dart';

sealed class UploadFormEvent extends Equatable {
  const UploadFormEvent();

  @override
  List<Object?> get props => [];
}

/// Opens the platform file picker to select a course material file.
final class UploadFilePickRequested extends UploadFormEvent {
  const UploadFilePickRequested();
}

/// Clears the currently selected file from the upload form.
final class UploadFileCleared extends UploadFormEvent {
  const UploadFileCleared();
}

/// Validates and submits the upload form fields together with the picked file.
final class UploadSubmitted extends UploadFormEvent {
  const UploadSubmitted({
    required this.uploaderId,
    required this.title,
    required this.major,
    required this.academicYear,
    required this.course,
  });

  final String uploaderId;
  final String title;
  final String major;
  final String academicYear;
  final String course;

  @override
  List<Object?> get props => [uploaderId, title, major, academicYear, course];
}

/// Resets the form state back to idle after a successful upload.
final class UploadFormReset extends UploadFormEvent {
  const UploadFormReset();
}

/// Dismisses the current error message after the UI has shown it.
final class UploadFormErrorDismissed extends UploadFormEvent {
  const UploadFormErrorDismissed();
}
