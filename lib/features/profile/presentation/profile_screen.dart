import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/screen_scaffold.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ScreenScaffold(
      title: strings.navProfile,
      body: EmptyState(icon: Icons.person_outline, message: strings.comingSoon),
    );
  }
}
