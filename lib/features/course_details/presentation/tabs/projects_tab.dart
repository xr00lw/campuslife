import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/async_item_list.dart';
import '../../application/course_details_providers.dart';
import '../widgets/project_tile.dart';
import '../widgets/add_project_sheet.dart';

class ProjectsTab extends ConsumerWidget {
  const ProjectsTab({super.key, required this.courseId});

  final int courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddProjectSheet.show(context, courseId),
        icon: const Icon(Icons.add),
        label: Text(strings.addProject),
      ),
      body: AsyncItemList(
        value: ref.watch(courseProjectsProvider(courseId)),
        emptyIcon: Icons.folder_open_outlined,
        emptyMessage: strings.noProjects,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemBuilder: (context, item) => ProjectTile(item: item),
      ),
    );
  }
}
