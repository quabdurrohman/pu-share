import '../data/upload_file_picker.dart';
import '../data/upload_item.dart';

/// Pure validation helpers for the course material upload form.
abstract final class UploadValidators {
  /// Maximum allowed upload file size (25 MB).
  static const int maxFileSizeBytes = 25 * 1024 * 1024;

  static String? title(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a material title.';
    if (trimmed.length < 4) return 'Title must be at least 4 characters.';
    if (trimmed.length > 80) return 'Title must be 80 characters or fewer.';
    return null;
  }

  static String? major(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Select a major.';
    if (!UploadCatalog.majors.contains(trimmed)) {
      return 'Select a valid major from the list.';
    }
    return null;
  }

  static String? academicYear(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Select an academic year.';
    if (!UploadCatalog.academicYears.contains(trimmed)) {
      return 'Select a valid academic year.';
    }
    return null;
  }

  static String? course(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter the course name or code.';
    if (trimmed.length < 2) return 'Course must be at least 2 characters.';
    return null;
  }

  static String? file(PickedUploadFile? file) {
    if (file == null) return 'Attach a course material file.';
    if (file.sizeBytes <= 0) return 'Selected file appears to be empty.';
    if (file.sizeBytes > maxFileSizeBytes) {
      return 'File must be 25 MB or smaller.';
    }
    if (!allowedMaterialExtensions.contains(file.extension)) {
      return 'Supported formats: ${allowedMaterialExtensions.join(', ').toUpperCase()}.';
    }
    return null;
  }
}
