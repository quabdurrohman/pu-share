part of 'my_uploads_bloc.dart';

enum MyUploadsStatus { initial, loading, loaded, empty, failure }

class MyUploadsState extends Equatable {
  const MyUploadsState({
    this.status = MyUploadsStatus.initial,
    this.items = const [],
    this.selectedTab = UploadStatus.accepted,
    this.deletingId,
    this.errorMessage,
  });

  final MyUploadsStatus status;
  final List<UploadItem> items;
  final UploadStatus selectedTab;
  final String? deletingId;
  final String? errorMessage;

  List<UploadItem> itemsFor(UploadStatus moderationStatus) {
    return items
        .where((item) => item.status == moderationStatus)
        .toList(growable: false);
  }

  int countFor(UploadStatus moderationStatus) {
    return items.where((item) => item.status == moderationStatus).length;
  }

  MyUploadsState copyWith({
    MyUploadsStatus? status,
    List<UploadItem>? items,
    UploadStatus? selectedTab,
    String? Function()? deletingId,
    String? Function()? errorMessage,
  }) {
    return MyUploadsState(
      status: status ?? this.status,
      items: items ?? this.items,
      selectedTab: selectedTab ?? this.selectedTab,
      deletingId: deletingId != null ? deletingId() : this.deletingId,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        selectedTab,
        deletingId,
        errorMessage,
      ];
}
