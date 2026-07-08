import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/model/user_guidance_model.dart';
import 'package:flutter/material.dart';

/// A page to display the generated documentation.
class DocumentationPage extends StatelessWidget {
  final DocumentationModel documentation;

  const DocumentationPage({super.key, required this.documentation});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generated Documentation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Application Name
                Text(
                  documentation.applicationName,
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Screens Section
                _buildSectionCard(
                  context: context,
                  title: 'Screens',
                  icon: Icons.screenshot_monitor,
                  items: documentation.screens.map((s) => s.screenName).toList(),
                ),
                const SizedBox(height: 16),

                // Workflow Section
                _buildSectionCard(
                  context: context,
                  title: 'Workflow',
                  icon: Icons.route,
                  items: documentation.workflow
                      .map((w) => "Step ${w.step}: ${w.description}")
                      .toList(),
                ),
                const SizedBox(height: 16),

                // Features Section
                _buildSectionCard(
                  context: context,
                  title: 'Features',
                  icon: Icons.star,
                  items: documentation.features.map((f) => f.featureName).toList(),
                ),
                const SizedBox(height: 16),

                // User Guidance Section
                _buildUserGuidanceCard(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A helper widget to build a section card with a title and a list of items.
  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<String> items,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const Divider(height: 24),
            if (items.isEmpty)
              const Text('No items found.', style: TextStyle(color: Colors.grey))
            else
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontSize: 16)),
                      Expanded(child: Text(item, style: const TextStyle(fontSize: 16))),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserGuidanceCard(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'User Guidance',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const Divider(height: 24),
            if (documentation.userGuidance.isEmpty)
              const Text('No guidance found.', style: TextStyle(color: Colors.grey))
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: documentation.userGuidance.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final UserGuidanceModel guidance = documentation.userGuidance[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Step ${guidance.step}', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(guidance.title, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        const Text('Instruction', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(guidance.instruction),
                        const SizedBox(height: 8),
                        const Text('Expected Result', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(guidance.expectedResult),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}


