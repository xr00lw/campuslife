import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/screen_scaffold.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ScreenScaffold(
      title: strings.navHome,
      body: EmptyState(icon: Icons.home_outlined, message: strings.comingSoon),
    );
  }
}
