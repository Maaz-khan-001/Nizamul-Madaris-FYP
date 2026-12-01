import 'package:flutter/material.dart';

import '../../../theme/app_theme_tokens.dart';

class UploadedFileCard extends StatelessWidget {
  const UploadedFileCard({
    super.key,
    required this.filename,
    this.subtitle,
    this.fileSizeBytes,
    this.onView,
    this.onDownload,
    this.onDelete,
    this.showSuccess = true,
  });

  final String filename;
  final String? subtitle;
  final int? fileSizeBytes;
  final VoidCallback? onView;
  final VoidCallback? onDownload;
  final VoidCallback? onDelete;
  final bool showSuccess;

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(
              Icons.description_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        filename,
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (showSuccess)
                      const Icon(
                        Icons.check_circle_outline,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                  ],
                ),
                if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    subtitle!,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (fileSizeBytes != null) ...[
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    formatFileSize(fileSizeBytes!),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (onView != null ||
                    onDownload != null ||
                    onDelete != null) ...[
                  const SizedBox(height: AppSpacing.s2),
                  Wrap(
                    spacing: AppSpacing.s2,
                    runSpacing: AppSpacing.s2,
                    children: [
                      if (onView != null)
                        IconButton(
                          icon: const Icon(
                            Icons.visibility_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          onPressed: onView,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          splashRadius: 18,
                          tooltip: 'Preview document',
                        ),
                      if (onDownload != null)
                        IconButton(
                          icon: const Icon(
                            Icons.download_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          onPressed: onDownload,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          splashRadius: 18,
                          tooltip: 'Download document',
                        ),
                      if (onDelete != null)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: AppColors.error,
                          ),
                          onPressed: onDelete,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          splashRadius: 18,
                          tooltip: 'Remove file',
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
