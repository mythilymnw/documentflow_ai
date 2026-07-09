import 'package:flutter/material.dart';

class ScreenCard extends StatelessWidget {
  final String screenName;
  final IconData icon;

  const ScreenCard({
    super.key,
    required this.screenName,
    this.icon = Icons.web_asset_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor),
      ),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(screenName, style: theme.textTheme.titleMedium),
        trailing: const Icon(Icons.chevron_right),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        onTap: () {
          // Placeholder for navigation or expansion
        },
      ),
    );
  }
}