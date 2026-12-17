part of 'my_uploads_bloc.dart';

sealed class MyUploadsEvent extends Equatable {
  const MyUploadsEvent();

  @override
  List<Object?> get props => [];
}

/// Loads all uploads owned by [uploaderId].
final class MyUploadsRequested extends MyUploadsEvent {
  const MyUploadsRequested({required this.uploaderId});

  final String uploaderId;

  @override
  List<Object?> get props => [uploaderId];
}

/// Switches the active moderation status tab.
final class MyUploadsTabChanged extends MyUploadsEvent {
  const MyUploadsTabChanged(this.status);

  final UploadStatus status;

  @override
  List<Object?> get props => [status];
}

/// Deletes an upload item and updates the current list.
final class MyUploadDeleted extends MyUploadsEvent {
  const MyUploadDeleted({
    required this.uploadId,
    required this.uploaderId,
  });

  final String uploadId;
  final String uploaderId;

  @override
  List<Object?> get props => [uploadId, uploaderId];
}
