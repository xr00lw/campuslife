import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/async_item_list.dart';
import '../../application/course_details_providers.dart';
import '../widgets/assignment_tile.dart';
import '../widgets/add_assignment_sheet.dart';

class AssignmentsTab extends ConsumerWidget {
  const AssignmentsTab({super.key, required this.courseId});

  final int courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddAssignmentSheet.show(context, courseId),
        icon: const Icon(Icons.add),
        label: Text(strings.addAssignment),
      ),
      body: AsyncItemList(
        value: ref.watch(courseAssignmentsProvider(courseId)),
        emptyIcon: Icons.assignment_outlined,
        emptyMessage: strings.noAssignments,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemBuilder: (context, item) => AssignmentTile(item: item),
      ),
    );
  }
}
