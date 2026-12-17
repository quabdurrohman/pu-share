# uploads/presentation/widgets

Reusable presentation widgets for displaying upload items and moderation badges.

## Files
- `upload_item_card.dart`: card displaying title, major/year/course metadata, file name/size, rejection reason, and optional delete button
- `upload_status_badge.dart`: color-coded pill badge for `Accepted`, `Pending`, and `Rejected` states

## Flow
`MyUploadsScreen` passes `UploadItem` data and delete callbacks down into `UploadItemCard` and `UploadStatusBadge`.

## Uses
- `uploads/data/`
