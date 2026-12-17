import 'package:equatable/equatable.dart';

/// Moderation status of an uploaded course material.
enum UploadStatus {
  accepted('Accepted'),
  pending('Pending'),
  rejected('Rejected');

  const UploadStatus(this.label);

  /// Human-readable tab and badge label.
  final String label;
}

/// Standard majors and academic years available in the PUShare upload form.
abstract final class UploadCatalog {
  static const List<String> majors = [
    'Software Engineering',
    'Computer Science',
    'Artificial Intelligence',
    'Cybersecurity',
    'Applied Mathematics',
    'Economics',
  ];

  static const List<String> academicYears = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
  ];
}

/// A course material uploaded by a student.
class UploadItem extends Equatable {
  const UploadItem({
    required this.id,
    required this.uploaderId,
    required this.title,
    required this.major,
    required this.academicYear,
    required this.course,
    required this.fileName,
    required this.fileSizeBytes,
    required this.status,
    required this.createdAt,
    this.filePath,
    this.rejectionReason,
  });

  final String id;
  final String uploaderId;
  final String title;
  final String major;
  final String academicYear;
  final String course;
  final String fileName;
  final int fileSizeBytes;
  final String? filePath;
  final UploadStatus status;
  final String? rejectionReason;
  final DateTime createdAt;

  /// Returns a compact human-readable file size string.
  String get formattedFileSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    final kb = fileSizeBytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }

  UploadItem copyWith({
    String? id,
    String? uploaderId,
    String? title,
    String? major,
    String? academicYear,
    String? course,
    String? fileName,
    int? fileSizeBytes,
    String? filePath,
    UploadStatus? status,
    String? rejectionReason,
    DateTime? createdAt,
  }) {
    return UploadItem(
      id: id ?? this.id,
      uploaderId: uploaderId ?? this.uploaderId,
      title: title ?? this.title,
      major: major ?? this.major,
      academicYear: academicYear ?? this.academicYear,
      course: course ?? this.course,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      filePath: filePath ?? this.filePath,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        uploaderId,
        title,
        major,
        academicYear,
        course,
        fileName,
        fileSizeBytes,
        filePath,
        status,
        rejectionReason,
        createdAt,
      ];
}
