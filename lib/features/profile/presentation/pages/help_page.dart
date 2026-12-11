import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/screen_padding.dart';
import '../widgets/help_manuals_card.dart';

/// Help & training (§18.3, §19): manuals and video tutorial inside the app.
/// Opened from the side menu; the same list is on the User Profile page.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(title: const Text('Help & training')),
      body: const SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: ScreenPadding(child: HelpManualsCard()),
        ),
      ),
    );
  }
}
