import 'upload_failure.dart';
import 'upload_file_picker.dart';
import 'upload_item.dart';

/// Contract for submitting, listing, and removing uploaded course materials.
abstract interface class UploadRepository {
  /// Fetches all uploads owned by [uploaderId], newest first.
  Future<List<UploadItem>> fetchMyUploads({required String uploaderId});

  /// Submits a new course material upload and returns the created record.
  Future<UploadItem> submitUpload({
    required String uploaderId,
    required String title,
    required String major,
    required String academicYear,
    required String course,
    required PickedUploadFile file,
  });

  /// Deletes an existing upload record by [uploadId].
  Future<void> deleteUpload({required String uploadId});
}

/// In-memory repository seeded with sample NUU course uploads.
///
/// Used until Firebase Storage and Firestore configuration are added at app level.
class InMemoryUploadRepository implements UploadRepository {
  InMemoryUploadRepository({
    List<UploadItem>? initialItems,
    this.delay = const Duration(milliseconds: 250),
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        _items = List<UploadItem>.from(initialItems ?? _defaultSeedItems());

  final Duration delay;
  final DateTime Function() _now;
  final List<UploadItem> _items;
  int _nextId = 100;

  @override
  Future<List<UploadItem>> fetchMyUploads({required String uploaderId}) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final owned = _items
        .where((item) => item.uploaderId == uploaderId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<UploadItem>.unmodifiable(owned);
  }

  @override
  Future<UploadItem> submitUpload({
    required String uploaderId,
    required String title,
    required String major,
    required String academicYear,
    required String course,
    required PickedUploadFile file,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);

    if (uploaderId.trim().isEmpty) {
      throw const UploadFailure('You must be signed in to upload materials.');
    }

    _nextId += 1;
    final created = UploadItem(
      id: 'upl-$_nextId',
      uploaderId: uploaderId.trim(),
      title: title.trim(),
      major: major.trim(),
      academicYear: academicYear.trim(),
      course: course.trim(),
      fileName: file.name,
      fileSizeBytes: file.sizeBytes,
      filePath: file.path,
      status: UploadStatus.pending,
      createdAt: _now(),
    );

    _items.insert(0, created);
    return created;
  }

  @override
  Future<void> deleteUpload({required String uploadId}) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);

    final index = _items.indexWhere((item) => item.id == uploadId);
    if (index == -1) {
      throw const UploadFailure('Upload could not be found.');
    }
    _items.removeAt(index);
  }

  static List<UploadItem> _defaultSeedItems() {
    return [
      UploadItem(
        id: 'upl-1',
        uploaderId: 'demo-student',
        title: 'SE202 Midterm Study Guide',
        major: 'Software Engineering',
        academicYear: '2nd Year',
        course: 'Mobile Programming',
        fileName: 'se202_midterm_guide.pdf',
        fileSizeBytes: 1480200,
        status: UploadStatus.accepted,
        createdAt: DateTime(2026, 12, 10, 14, 20),
      ),
      UploadItem(
        id: 'upl-2',
        uploaderId: 'demo-student',
        title: 'Flutter Bloc Architecture Cheat Sheet',
        major: 'Software Engineering',
        academicYear: '2nd Year',
        course: 'Mobile Programming',
        fileName: 'flutter_bloc_notes.pdf',
        fileSizeBytes: 642500,
        status: UploadStatus.accepted,
        createdAt: DateTime(2026, 12, 12, 11, 5),
      ),
      UploadItem(
        id: 'upl-3',
        uploaderId: 'demo-student',
        title: 'Linear Algebra Week 9 Problem Set',
        major: 'Computer Science',
        academicYear: '1st Year',
        course: 'Linear Algebra',
        fileName: 'linalg_week9_solutions.pdf',
        fileSizeBytes: 915300,
        status: UploadStatus.pending,
        createdAt: DateTime(2026, 12, 15, 16, 45),
      ),
      UploadItem(
        id: 'upl-4',
        uploaderId: 'demo-student',
        title: 'Operating Systems Lab 4 Slides',
        major: 'Computer Science',
        academicYear: '3rd Year',
        course: 'Operating Systems',
        fileName: 'os_lab4_threads.pptx',
        fileSizeBytes: 2340100,
        status: UploadStatus.pending,
        createdAt: DateTime(2026, 12, 16, 18, 10),
      ),
      UploadItem(
        id: 'upl-5',
        uploaderId: 'demo-student',
        title: 'Scanned Exam Draft (Unreadable)',
        major: 'Software Engineering',
        academicYear: '2nd Year',
        course: 'Database Systems',
        fileName: 'db_notes_draft.pdf',
        fileSizeBytes: 312400,
        status: UploadStatus.rejected,
        rejectionReason: 'Pages are blurry and missing course syllabus topic.',
        createdAt: DateTime(2026, 12, 11, 9, 30),
      ),
    ];
  }
}
