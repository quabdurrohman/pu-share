import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pushare/core/router/app_routes.dart';
import 'package:pushare/features/uploads/data/upload_failure.dart';
import 'package:pushare/features/uploads/data/upload_file_picker.dart';
import 'package:pushare/features/uploads/data/upload_item.dart';
import 'package:pushare/features/uploads/data/upload_repository.dart';
import 'package:pushare/features/uploads/presentation/my_uploads_screen.dart';
import 'package:pushare/features/uploads/presentation/upload_screen.dart';

class _TestFilePicker implements UploadFilePicker {
  _TestFilePicker(this.file);

  final PickedUploadFile? file;

  @override
  Future<PickedUploadFile?> pickMaterialFile() async => file;
}

class _FlakyUploadRepository implements UploadRepository {
  _FlakyUploadRepository(this._delegate);

  final InMemoryUploadRepository _delegate;
  bool shouldFailNextFetch = true;

  @override
  Future<void> deleteUpload({required String uploadId}) {
    return _delegate.deleteUpload(uploadId: uploadId);
  }

  @override
  Future<List<UploadItem>> fetchMyUploads({required String uploaderId}) async {
    if (shouldFailNextFetch) {
      shouldFailNextFetch = false;
      throw const UploadFailure('Temporary connection error');
    }
    return _delegate.fetchMyUploads(uploaderId: uploaderId);
  }

  @override
  Future<UploadItem> submitUpload({
    required String uploaderId,
    required String title,
    required String major,
    required String academicYear,
    required String course,
    required PickedUploadFile file,
  }) {
    return _delegate.submitUpload(
      uploaderId: uploaderId,
      title: title,
      major: major,
      academicYear: academicYear,
      course: course,
      file: file,
    );
  }
}

Widget _wrapWithRouter(Widget home, {required String initialLocation}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.upload,
        builder: (context, state) =>
            initialLocation == AppRoutes.upload ? home : const Scaffold(),
      ),
      GoRoute(
        path: AppRoutes.myUploads,
        builder: (context, state) =>
            initialLocation == AppRoutes.myUploads ? home : const Scaffold(),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

void main() {
  group('UploadScreen', () {
    testWidgets('shows validation errors on empty submit and succeeds once valid',
        (tester) async {
      final repo = InMemoryUploadRepository(
        initialItems: const [],
        delay: Duration.zero,
      );
      const picked = PickedUploadFile(
        name: 'algorithms_week3.pdf',
        sizeBytes: 5120,
      );

      await tester.pumpWidget(
        _wrapWithRouter(
          UploadScreen(
            uploaderId: 'demo-student',
            uploadRepository: repo,
            filePicker: _TestFilePicker(picked),
          ),
          initialLocation: AppRoutes.upload,
        ),
      );

      await tester.tap(find.byKey(const Key('upload_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a material title.'), findsOneWidget);
      expect(find.text('Attach a course material file.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('upload_title_field')),
        'Algorithms Lecture 3',
      );
      await tester.tap(find.byKey(const Key('upload_major_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Software Engineering').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('upload_year_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2nd Year').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('upload_course_field')),
        'Algorithms',
      );
      await tester.tap(find.byKey(const Key('pick_file_button')));
      await tester.pumpAndSettle();
      expect(find.text('algorithms_week3.pdf'), findsOneWidget);

      await tester.tap(find.byKey(const Key('upload_submit_button')));
      await tester.pumpAndSettle();

      final saved = await repo.fetchMyUploads(uploaderId: 'demo-student');
      expect(saved, hasLength(1));
      expect(saved.first.title, 'Algorithms Lecture 3');
      expect(saved.first.status, UploadStatus.pending);
    });
  });

  group('MyUploadsScreen', () {
    testWidgets('switches between Accepted, Pending, and Rejected tabs',
        (tester) async {
      final repo = InMemoryUploadRepository(delay: Duration.zero);

      await tester.pumpWidget(
        _wrapWithRouter(
          MyUploadsScreen(
            uploaderId: 'demo-student',
            uploadRepository: repo,
          ),
          initialLocation: AppRoutes.myUploads,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SE202 Midterm Study Guide'), findsOneWidget);

      await tester.tap(find.text('Pending (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Linear Algebra Week 9 Problem Set'), findsOneWidget);

      await tester.tap(find.text('Rejected (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Scanned Exam Draft (Unreadable)'), findsOneWidget);
      expect(
        find.textContaining('Pages are blurry and missing course syllabus topic.'),
        findsOneWidget,
      );
    });

    testWidgets('shows Retry on failure and recovers when tapped',
        (tester) async {
      final flakyRepo = _FlakyUploadRepository(
        InMemoryUploadRepository(delay: Duration.zero),
      );

      await tester.pumpWidget(
        _wrapWithRouter(
          MyUploadsScreen(
            uploaderId: 'demo-student',
            uploadRepository: flakyRepo,
          ),
          initialLocation: AppRoutes.myUploads,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Temporary connection error'), findsOneWidget);
      expect(find.byKey(const Key('uploads_retry_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('uploads_retry_button')));
      await tester.pumpAndSettle();

      expect(find.text('SE202 Midterm Study Guide'), findsOneWidget);
    });
  });
}
