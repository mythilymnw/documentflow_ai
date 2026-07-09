import 'package:docuflow_ai/widgets/documentation_card.dart';
import 'package:flutter/material.dart';

class FeatureCard extends StatelessWidget {
  final String featureName;
  final String description;
  final IconData icon;
  final Color borderColor;

  const FeatureCard({
    super.key,
    required this.featureName,
    required this.description,
    this.icon = Icons.star_outline,
    this.borderColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DocumentationCard(
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: borderColor.withOpacity(0.8),
              width: 4,
            ),
          ),
        ),
        padding: const EdgeInsets.only(left: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 36),
            const SizedBox(height: 16),
            Text(
              featureName,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  description,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}