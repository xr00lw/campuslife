import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/async_item_list.dart';
import '../../application/course_details_providers.dart';
import '../widgets/exam_tile.dart';

class ExamsTab extends ConsumerWidget {
  const ExamsTab({super.key, required this.courseId});

  final int courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncItemList(
      value: ref.watch(courseExamsProvider(courseId)),
      emptyIcon: Icons.star_border,
      emptyMessage: AppStrings.of(context).noExams,
      itemBuilder: (context, item) => ExamTile(item: item),
    );
  }
}
