import 'package:docuflow_ai/widgets/documentation_card.dart';
import 'package:flutter/material.dart';

class TableOfContents extends StatelessWidget {
  final Map<String, GlobalKey> sectionKeys;

  const TableOfContents({
    super.key,
    required this.sectionKeys,
  });

  @override
  Widget build(BuildContext context) {
    return DocumentationCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Table of Contents',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...sectionKeys.entries.map((entry) {
            return _buildTocItem(context, title: entry.key, sectionKey: entry.value);
          }),
        ],
      ),
    );
  }

  Widget _buildTocItem(BuildContext context, {required String title, required GlobalKey sectionKey}) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        Scrollable.ensureVisible(
          sectionKey.currentContext!,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: [
            Icon(Icons.arrow_right, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}