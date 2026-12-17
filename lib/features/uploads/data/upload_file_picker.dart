import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';

import 'upload_failure.dart';

/// Allowed document extensions for course material uploads.
const List<String> allowedMaterialExtensions = [
  'pdf',
  'doc',
  'docx',
  'ppt',
  'pptx',
  'txt',
];

/// Metadata for a file selected by the user prior to upload.
class PickedUploadFile extends Equatable {
  const PickedUploadFile({
    required this.name,
    required this.sizeBytes,
    this.path,
  });

  final String name;
  final int sizeBytes;
  final String? path;

  /// Lowercase extension without a leading dot, or an empty string if none.
  String get extension {
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == name.length - 1) return '';
    return name.substring(dotIndex + 1).toLowerCase();
  }

  /// Returns a compact human-readable file size string.
  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    final kb = sizeBytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  List<Object?> get props => [name, sizeBytes, path];
}

/// Abstracts file selection so UI and Blocs can be tested without device plugins.
abstract interface class UploadFilePicker {
  /// Opens the platform picker and returns the chosen file, or `null` if cancelled.
  Future<PickedUploadFile?> pickMaterialFile();
}

/// Device implementation backed by `package:file_picker`.
class DeviceUploadFilePicker implements UploadFilePicker {
  const DeviceUploadFilePicker();

  @override
  Future<PickedUploadFile?> pickMaterialFile() async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        dialogTitle: 'Select course material',
        type: FileType.custom,
        allowedExtensions: allowedMaterialExtensions,
      );
      if (file == null) return null;

      final sizeBytes = file.lengthSync() ?? await file.length() ?? 0;

      return PickedUploadFile(
        name: file.name,
        sizeBytes: sizeBytes,
        path: file.path,
      );
    } on UploadFailure {
      rethrow;
    } catch (_) {
      throw const UploadFailure(
        'Could not open file picker. Please check storage permissions and try again.',
      );
    }
  }
}
