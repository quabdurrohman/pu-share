import 'package:flutter_test/flutter_test.dart';
import 'package:pushare/features/uploads/bloc/my_uploads_bloc.dart';
import 'package:pushare/features/uploads/bloc/upload_form_bloc.dart';
import 'package:pushare/features/uploads/data/upload_failure.dart';
import 'package:pushare/features/uploads/data/upload_file_picker.dart';
import 'package:pushare/features/uploads/data/upload_item.dart';
import 'package:pushare/features/uploads/data/upload_repository.dart';

class _FakeFilePicker implements UploadFilePicker {
  _FakeFilePicker({this.fileToReturn, this.error});

  final PickedUploadFile? fileToReturn;
  final Object? error;

  @override
  Future<PickedUploadFile?> pickMaterialFile() async {
    if (error != null) throw error!;
    return fileToReturn;
  }
}

class _FailingUploadRepository implements UploadRepository {
  @override
  Future<void> deleteUpload({required String uploadId}) async {
    throw const UploadFailure('Delete failed');
  }

  @override
  Future<List<UploadItem>> fetchMyUploads({required String uploaderId}) async {
    throw const UploadFailure('Network unavailable');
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
    throw const UploadFailure('Server rejected upload');
  }
}

void main() {
  group('UploadFormBloc', () {
    test('picks a valid file and submits a new pending upload', () async {
      final repo = InMemoryUploadRepository(
        initialItems: const [],
        delay: Duration.zero,
      );
      const pickedFile = PickedUploadFile(
        name: 'se202_notes.pdf',
        sizeBytes: 2048,
      );
      final bloc = UploadFormBloc(
        uploadRepository: repo,
        filePicker: _FakeFilePicker(fileToReturn: pickedFile),
      );
      addTearDown(bloc.close);

      bloc.add(const UploadFilePickRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<UploadFormState>(
            (state) => !state.isPickingFile && state.selectedFile == pickedFile,
          ),
        ),
      );

      bloc.add(const UploadSubmitted(
        uploaderId: 'student-1',
        title: 'SE202 Lecture Notes',
        major: 'Software Engineering',
        academicYear: '2nd Year',
        course: 'Mobile Programming',
      ));

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<UploadFormState>(
            (state) =>
                state.status == UploadFormStatus.success &&
                state.submittedItem?.status == UploadStatus.pending &&
                state.selectedFile == null,
          ),
        ),
      );
    });

    test('emits failure when picking an unsupported file extension', () async {
      final bloc = UploadFormBloc(
        uploadRepository: InMemoryUploadRepository(delay: Duration.zero),
        filePicker: _FakeFilePicker(
          fileToReturn: const PickedUploadFile(
            name: 'archive.zip',
            sizeBytes: 1024,
          ),
        ),
      );
      addTearDown(bloc.close);

      bloc.add(const UploadFilePickRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<UploadFormState>(
            (state) =>
                state.status == UploadFormStatus.failure &&
                state.selectedFile == null &&
                state.errorMessage != null,
          ),
        ),
      );
    });
    test('emits failure when file picker throws UploadFailure', () async {
      final bloc = UploadFormBloc(
        uploadRepository: InMemoryUploadRepository(delay: Duration.zero),
        filePicker: _FakeFilePicker(
          error: const UploadFailure('Storage permission denied'),
        ),
      );
      addTearDown(bloc.close);

      bloc.add(const UploadFilePickRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<UploadFormState>(
            (state) =>
                state.status == UploadFormStatus.failure &&
                state.errorMessage == 'Storage permission denied',
          ),
        ),
      );
    });
  });

  group('MyUploadsBloc', () {
    test('loads uploads, counts statuses, and deletes an item', () async {
      final repo = InMemoryUploadRepository(delay: Duration.zero);
      final bloc = MyUploadsBloc(uploadRepository: repo);
      addTearDown(bloc.close);

      bloc.add(const MyUploadsRequested(uploaderId: 'demo-student'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<MyUploadsState>(
            (state) =>
                state.status == MyUploadsStatus.loaded &&
                state.countFor(UploadStatus.accepted) == 2 &&
                state.countFor(UploadStatus.pending) == 2 &&
                state.countFor(UploadStatus.rejected) == 1,
          ),
        ),
      );

      bloc.add(const MyUploadDeleted(
        uploadId: 'upl-5',
        uploaderId: 'demo-student',
      ));
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<MyUploadsState>(
            (state) =>
                state.deletingId == null &&
                state.countFor(UploadStatus.rejected) == 0,
          ),
        ),
      );
    });

    test('emits empty when user has no uploads and failure when repo throws',
        () async {
      final emptyBloc = MyUploadsBloc(
        uploadRepository: InMemoryUploadRepository(
          initialItems: const [],
          delay: Duration.zero,
        ),
      );
      addTearDown(emptyBloc.close);

      emptyBloc.add(const MyUploadsRequested(uploaderId: 'demo-student'));
      await expectLater(
        emptyBloc.stream,
        emitsThrough(
          predicate<MyUploadsState>(
            (state) => state.status == MyUploadsStatus.empty,
          ),
        ),
      );

      final failingBloc = MyUploadsBloc(
        uploadRepository: _FailingUploadRepository(),
      );
      addTearDown(failingBloc.close);

      failingBloc.add(const MyUploadsRequested(uploaderId: 'demo-student'));
      await expectLater(
        failingBloc.stream,
        emitsThrough(
          predicate<MyUploadsState>(
            (state) =>
                state.status == MyUploadsStatus.failure &&
                state.errorMessage == 'Network unavailable',
          ),
        ),
      );
    });
  });
}
