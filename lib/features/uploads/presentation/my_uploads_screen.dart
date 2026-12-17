import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/app_drawer.dart';
import '../bloc/my_uploads_bloc.dart';
import '../data/upload_item.dart';
import '../data/upload_repository.dart';
import 'widgets/upload_item_card.dart';

/// Displays the current student's uploads grouped by Accepted, Pending, and Rejected tabs.
class MyUploadsScreen extends StatelessWidget {
  const MyUploadsScreen({
    super.key,
    this.uploaderId = 'demo-student',
    this.uploadRepository,
  });

  final String uploaderId;
  final UploadRepository? uploadRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyUploadsBloc(
        uploadRepository: uploadRepository ?? InMemoryUploadRepository(),
      )..add(MyUploadsRequested(uploaderId: uploaderId)),
      child: MyUploadsView(uploaderId: uploaderId),
    );
  }
}

/// Inner view separated from [BlocProvider] so widget tests can inject a mock Bloc.
class MyUploadsView extends StatelessWidget {
  const MyUploadsView({super.key, required this.uploaderId});

  final String uploaderId;

  static const _tabs = [
    UploadStatus.accepted,
    UploadStatus.pending,
    UploadStatus.rejected,
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: BlocConsumer<MyUploadsBloc, MyUploadsState>(
        listenWhen: (previous, current) =>
            previous.errorMessage != current.errorMessage &&
            current.status != MyUploadsStatus.failure &&
            current.errorMessage != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('My uploads'),
              bottom: TabBar(
                onTap: (index) => context
                    .read<MyUploadsBloc>()
                    .add(MyUploadsTabChanged(_tabs[index])),
                tabs: _tabs
                    .map(
                      (status) => Tab(
                        text: '${status.label} (${state.countFor(status)})',
                      ),
                    )
                    .toList(),
              ),
            ),
            drawer: const AppDrawer(),
            floatingActionButton: FloatingActionButton.extended(
              key: const Key('new_upload_fab'),
              onPressed: () => context.go(AppRoutes.upload),
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload'),
            ),
            body: switch (state.status) {
              MyUploadsStatus.initial ||
              MyUploadsStatus.loading =>
                const Center(child: CircularProgressIndicator()),
              MyUploadsStatus.failure => _UploadsErrorState(
                  message:
                      state.errorMessage ?? 'Could not load your uploads.',
                  onRetry: () => context
                      .read<MyUploadsBloc>()
                      .add(MyUploadsRequested(uploaderId: uploaderId)),
                ),
              MyUploadsStatus.empty => _UploadsEmptyState(
                  message: 'You have not uploaded any materials yet.',
                  actionLabel: 'Upload material',
                  onAction: () => context.go(AppRoutes.upload),
                ),
              MyUploadsStatus.loaded => TabBarView(
                  children: _tabs
                      .map(
                        (status) => _StatusTabList(
                          status: status,
                          items: state.itemsFor(status),
                          deletingId: state.deletingId,
                          uploaderId: uploaderId,
                        ),
                      )
                      .toList(),
                ),
            },
          );
        },
      ),
    );
  }
}

class _StatusTabList extends StatelessWidget {
  const _StatusTabList({
    required this.status,
    required this.items,
    required this.deletingId,
    required this.uploaderId,
  });

  final UploadStatus status;
  final List<UploadItem> items;
  final String? deletingId;
  final String uploaderId;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _UploadsEmptyState(
        message: 'No ${status.label.toLowerCase()} uploads.',
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context
            .read<MyUploadsBloc>()
            .add(MyUploadsRequested(uploaderId: uploaderId));
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 88),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return UploadItemCard(
            item: item,
            isDeleting: deletingId == item.id,
            onDelete: item.status == UploadStatus.accepted
                ? null
                : () => context.read<MyUploadsBloc>().add(
                      MyUploadDeleted(
                        uploadId: item.id,
                        uploaderId: uploaderId,
                      ),
                    ),
          );
        },
      ),
    );
  }
}

class _UploadsErrorState extends StatelessWidget {
  const _UploadsErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('uploads_retry_button'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadsEmptyState extends StatelessWidget {
  const _UploadsEmptyState({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.upload_file),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
