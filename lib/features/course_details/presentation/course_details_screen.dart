import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/screen_scaffold.dart';

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({super.key, required this.courseId});

  final int courseId;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ScreenScaffold(
      title: strings.courseDetails,
      body: EmptyState(
        icon: Icons.menu_book_outlined,
        message: strings.comingSoon,
      ),
    );
  }
}
