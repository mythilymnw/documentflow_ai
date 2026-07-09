import 'package:docuflow_ai/model/workflow_model.dart';
import 'package:docuflow_ai/widgets/documentation_card.dart';
import 'package:flutter/material.dart';

class WorkflowTimeline extends StatelessWidget {
  final List<WorkflowModel> workflowSteps;

  const WorkflowTimeline({
    super.key,
    required this.workflowSteps,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: workflowSteps.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final step = workflowSteps[index];
        final isLast = index == workflowSteps.length - 1;

        return IntrinsicHeight(
          child: Row(
            children: [
              _buildTimelineConnector(context, isLast: isLast, index: index),
              Expanded(
                child: _buildStepContent(context, step),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineConnector(BuildContext context, {required bool isLast, required int index}) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 40,
      child: Column(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.primary,
            ),
            child: Center(
              child: Icon(
                _getIconForIndex(index),
                color: theme.colorScheme.onPrimary,
                size: 16,
              ),
            ),
          ),
          if (!isLast)
            Expanded(
              child: Container(
                width: 2,
                color: theme.colorScheme.primary.withOpacity(0.3),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStepContent(BuildContext context, WorkflowModel step) {
    final theme = Theme.of(context);
    final title = _extractTitleFromDescription(step.description);

    return Padding(
      padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 24.0),
      child: DocumentationCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              step.description,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _extractTitleFromDescription(String description) {
    // This is a simple heuristic. A more robust implementation might
    // involve a more sophisticated NLP model or a different data structure.
    final sentences = description.split('. ');
    if (sentences.isEmpty) return 'Workflow Stage';

    final firstSentence = sentences.first;
    final words = firstSentence.split(' ');
    if (words.length > 2 && words[0].toLowerCase() == 'user') {
      // e.g., "User opens the app" -> "Opens The App"
      return words.sublist(1).map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
    }
    // Return first 3 words as a fallback
    return words.take(3).join(' ');
  }

  IconData _getIconForIndex(int index) {
    final icons = [
      Icons.flag_outlined,
      Icons.login,
      Icons.dashboard_outlined,
      Icons.edit_document,
      Icons.save_alt,
      Icons.check_circle_outline,
    ];
    return icons[index % icons.length];
  }
}