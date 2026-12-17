import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/upload_failure.dart';
import '../data/upload_file_picker.dart';
import '../data/upload_item.dart';
import '../data/upload_repository.dart';
import 'upload_validators.dart';

part 'upload_form_event.dart';
part 'upload_form_state.dart';

/// Manages file selection, validation, and submission for new course uploads.
class UploadFormBloc extends Bloc<UploadFormEvent, UploadFormState> {
  UploadFormBloc({
    required UploadRepository uploadRepository,
    required this.filePicker,
  })  : _repository = uploadRepository,
        super(const UploadFormState()) {
    on<UploadFilePickRequested>(_onFilePickRequested);
    on<UploadFileCleared>(_onFileCleared);
    on<UploadSubmitted>(_onSubmitted);
    on<UploadFormReset>(_onReset);
    on<UploadFormErrorDismissed>(_onErrorDismissed);
  }

  final UploadRepository _repository;
  final UploadFilePicker filePicker;

  Future<void> _onFilePickRequested(
    UploadFilePickRequested event,
    Emitter<UploadFormState> emit,
  ) async {
    emit(state.copyWith(isPickingFile: true, errorMessage: () => null));
    try {
      final picked = await filePicker.pickMaterialFile();
      if (picked == null) {
        emit(state.copyWith(isPickingFile: false));
        return;
      }

      final fileError = UploadValidators.file(picked);
      if (fileError != null) {
        emit(state.copyWith(
          status: UploadFormStatus.failure,
          isPickingFile: false,
          errorMessage: () => fileError,
        ));
        return;
      }

      emit(state.copyWith(
        status: UploadFormStatus.initial,
        isPickingFile: false,
        selectedFile: () => picked,
      ));
    } on UploadFailure catch (failure) {
      emit(state.copyWith(
        status: UploadFormStatus.failure,
        isPickingFile: false,
        errorMessage: () => failure.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: UploadFormStatus.failure,
        isPickingFile: false,
        errorMessage: () => 'Could not select the file. Please try again.',
      ));
    }
  }

  void _onFileCleared(UploadFileCleared event, Emitter<UploadFormState> emit) {
    emit(state.copyWith(
      selectedFile: () => null,
      errorMessage: () => null,
    ));
  }

  Future<void> _onSubmitted(
    UploadSubmitted event,
    Emitter<UploadFormState> emit,
  ) async {
    final validationError = _validateSubmission(event);
    if (validationError != null) {
      emit(state.copyWith(
        status: UploadFormStatus.failure,
        errorMessage: () => validationError,
      ));
      return;
    }

    final file = state.selectedFile!;
    emit(state.copyWith(
      status: UploadFormStatus.submitting,
      errorMessage: () => null,
    ));

    try {
      final created = await _repository.submitUpload(
        uploaderId: event.uploaderId,
        title: event.title,
        major: event.major,
        academicYear: event.academicYear,
        course: event.course,
        file: file,
      );
      emit(state.copyWith(
        status: UploadFormStatus.success,
        selectedFile: () => null,
        submittedItem: () => created,
      ));
    } on UploadFailure catch (failure) {
      emit(state.copyWith(
        status: UploadFormStatus.failure,
        errorMessage: () => failure.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: UploadFormStatus.failure,
        errorMessage: () => 'Upload failed. Please try again.',
      ));
    }
  }

  void _onReset(UploadFormReset event, Emitter<UploadFormState> emit) {
    emit(const UploadFormState());
  }

  void _onErrorDismissed(
    UploadFormErrorDismissed event,
    Emitter<UploadFormState> emit,
  ) {
    emit(state.copyWith(
      status: UploadFormStatus.initial,
      errorMessage: () => null,
    ));
  }

  String? _validateSubmission(UploadSubmitted event) {
    return UploadValidators.title(event.title) ??
        UploadValidators.major(event.major) ??
        UploadValidators.academicYear(event.academicYear) ??
        UploadValidators.course(event.course) ??
        UploadValidators.file(state.selectedFile);
  }
}
