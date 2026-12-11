import 'package:flutter/material.dart';

import '../../../../core/widgets/common_widgets.dart';

/// Training and manuals that must be reachable inside the app (§18.3):
/// training manual, video tutorial, installation & commissioning manual and
/// troubleshooting manual. The documents are not provided yet, so each one
/// says "coming soon".
class HelpManualsCard extends StatelessWidget {
  const HelpManualsCard({super.key});

  static const _manuals = [
    (Icons.menu_book_outlined, 'Training manual'),
    (Icons.ondemand_video_outlined, 'Training video tutorial'),
    (Icons.build_outlined, 'Installation & commissioning manual'),
    (Icons.troubleshoot, 'Troubleshooting manual'),
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (final (icon, title) in _manuals)
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showComingSoon(context, title),
            ),
        ],
      ),
    );
  }
}
