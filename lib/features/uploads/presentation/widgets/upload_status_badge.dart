import 'package:flutter/material.dart';

import '../../data/upload_item.dart';

/// Displays a color-coded status pill for an [UploadStatus].
class UploadStatusBadge extends StatelessWidget {
  const UploadStatusBadge({super.key, required this.status});

  final UploadStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground, icon) = switch (status) {
      UploadStatus.accepted => (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
          Icons.check_circle_outline,
        ),
      UploadStatus.pending => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
          Icons.schedule,
        ),
      UploadStatus.rejected => (
          scheme.errorContainer,
          scheme.onErrorContainer,
          Icons.cancel_outlined,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
