part of 'upload_form_bloc.dart';

enum UploadFormStatus { initial, submitting, success, failure }

class UploadFormState extends Equatable {
  const UploadFormState({
    this.status = UploadFormStatus.initial,
    this.selectedFile,
    this.isPickingFile = false,
    this.submittedItem,
    this.errorMessage,
  });

  final UploadFormStatus status;
  final PickedUploadFile? selectedFile;
  final bool isPickingFile;
  final UploadItem? submittedItem;
  final String? errorMessage;

  bool get isSubmitting => status == UploadFormStatus.submitting;

  UploadFormState copyWith({
    UploadFormStatus? status,
    PickedUploadFile? Function()? selectedFile,
    bool? isPickingFile,
    UploadItem? Function()? submittedItem,
    String? Function()? errorMessage,
  }) {
    return UploadFormState(
      status: status ?? this.status,
      selectedFile: selectedFile != null ? selectedFile() : this.selectedFile,
      isPickingFile: isPickingFile ?? this.isPickingFile,
      submittedItem:
          submittedItem != null ? submittedItem() : this.submittedItem,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        selectedFile,
        isPickingFile,
        submittedItem,
        errorMessage,
      ];
}
