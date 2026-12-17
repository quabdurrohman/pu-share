import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/upload_failure.dart';
import '../data/upload_item.dart';
import '../data/upload_repository.dart';

part 'my_uploads_event.dart';
part 'my_uploads_state.dart';

/// Loads and manages the current student's uploaded materials by status tab.
class MyUploadsBloc extends Bloc<MyUploadsEvent, MyUploadsState> {
  MyUploadsBloc({required UploadRepository uploadRepository})
      : _repository = uploadRepository,
        super(const MyUploadsState()) {
    on<MyUploadsRequested>(_onRequested);
    on<MyUploadsTabChanged>(_onTabChanged);
    on<MyUploadDeleted>(_onDeleted);
  }

  final UploadRepository _repository;

  Future<void> _onRequested(
    MyUploadsRequested event,
    Emitter<MyUploadsState> emit,
  ) async {
    emit(state.copyWith(
      status: MyUploadsStatus.loading,
      errorMessage: () => null,
    ));
    try {
      final items = await _repository.fetchMyUploads(
        uploaderId: event.uploaderId,
      );
      emit(state.copyWith(
        status:
            items.isEmpty ? MyUploadsStatus.empty : MyUploadsStatus.loaded,
        items: items,
      ));
    } on UploadFailure catch (failure) {
      emit(state.copyWith(
        status: MyUploadsStatus.failure,
        errorMessage: () => failure.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: MyUploadsStatus.failure,
        errorMessage: () => 'Could not load your uploads. Please try again.',
      ));
    }
  }

  void _onTabChanged(
    MyUploadsTabChanged event,
    Emitter<MyUploadsState> emit,
  ) {
    emit(state.copyWith(selectedTab: event.status));
  }

  Future<void> _onDeleted(
    MyUploadDeleted event,
    Emitter<MyUploadsState> emit,
  ) async {
    emit(state.copyWith(
      deletingId: () => event.uploadId,
      errorMessage: () => null,
    ));
    try {
      await _repository.deleteUpload(uploadId: event.uploadId);
      final updated = state.items
          .where((item) => item.id != event.uploadId)
          .toList(growable: false);
      emit(state.copyWith(
        status:
            updated.isEmpty ? MyUploadsStatus.empty : MyUploadsStatus.loaded,
        items: updated,
        deletingId: () => null,
      ));
    } on UploadFailure catch (failure) {
      emit(state.copyWith(
        deletingId: () => null,
        errorMessage: () => failure.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        deletingId: () => null,
        errorMessage: () => 'Could not delete upload. Please try again.',
      ));
    }
  }
}
