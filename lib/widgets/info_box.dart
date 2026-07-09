import 'package:flutter/material.dart';

enum InfoBoxType { info, warning, tip, success }

class InfoBox extends StatelessWidget {
  final String title;
  final String content;
  final InfoBoxType type;

  const InfoBox({
    super.key,
    required this.title,
    required this.content,
    this.type = InfoBoxType.info,
  });

  Color _getBorderColor(BuildContext context) {
    final theme = Theme.of(context);
    switch (type) {
      case InfoBoxType.info:
        return theme.colorScheme.primary;
      case InfoBoxType.warning:
        return theme.colorScheme.error;
      case InfoBoxType.tip:
        return Colors.green.shade700;
      case InfoBoxType.success:
        return Colors.blue.shade700;
    }
  }

  IconData _getIcon() {
    switch (type) {
      case InfoBoxType.info:
        return Icons.info_outline;
      case InfoBoxType.warning:
        return Icons.warning_amber_rounded;
      case InfoBoxType.tip:
        return Icons.lightbulb_outline;
      case InfoBoxType.success:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getBorderColor(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.05),
        border: Border(
          left: BorderSide(
            color: color,
            width: 5,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(_getIcon(), color: color, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}