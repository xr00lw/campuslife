import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/async_item_list.dart';
import '../../application/course_details_providers.dart';
import '../widgets/exam_tile.dart';
import '../widgets/add_exam_sheet.dart';

class ExamsTab extends ConsumerWidget {
  const ExamsTab({super.key, required this.courseId});

  final int courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddExamSheet.show(context, courseId),
        icon: const Icon(Icons.add),
        label: Text(strings.addExam),
      ),
      body: AsyncItemList(
        value: ref.watch(courseExamsProvider(courseId)),
        emptyIcon: Icons.star_border,
        emptyMessage: strings.noExams,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemBuilder: (context, item) => ExamTile(item: item),
      ),
    );
  }
}
