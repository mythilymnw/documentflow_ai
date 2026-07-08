import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class VideoUploadZone extends StatelessWidget {
  final PlatformFile? selectedFile;
  final bool isLoading;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const VideoUploadZone({
    super.key,
    required this.selectedFile,
    required this.isLoading,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasFile = selectedFile != null;

    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        decoration: BoxDecoration(
          color: hasFile
              ? theme.colorScheme.primaryContainer.withValues(alpha: 0.15)
              : theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasFile ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
            width: 1.5,
          ),
        ),
        child: isLoading
            ? const Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Opening file explorer...'),
          ],
        )
            : !hasFile
            ? _buildEmptyState(theme)
            : _buildSelectedState(theme),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Column(
      children: [
        Icon(
          Icons.cloud_upload_outlined,
          size: 44,
          color: theme.colorScheme.secondary,
        ),
        const SizedBox(height: 16),
        Text(
          'Select your demo video',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          'MP4, MOV up to 100MB',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildSelectedState(ThemeData theme) {
    final fileSizeMb = (selectedFile!.size / (1024 * 1024)).toStringAsFixed(2);

    return Column(
      children: [
        Icon(
          Icons.video_file_rounded,
          size: 44,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          selectedFile!.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          '$fileSizeMb MB',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: onRemove,
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('Remove video'),
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
        )
      ],
    );
  }
}
