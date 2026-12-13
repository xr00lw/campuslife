import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/async_item_list.dart';
import '../../application/course_details_providers.dart';
import '../widgets/assignment_tile.dart';

class AssignmentsTab extends ConsumerWidget {
  const AssignmentsTab({super.key, required this.courseId});

  final int courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncItemList(
      value: ref.watch(courseAssignmentsProvider(courseId)),
      emptyIcon: Icons.assignment_outlined,
      emptyMessage: AppStrings.of(context).noAssignments,
      itemBuilder: (context, item) => AssignmentTile(item: item),
    );
  }
}
