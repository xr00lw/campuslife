import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/async_item_list.dart';
import '../../application/course_details_providers.dart';
import '../widgets/project_tile.dart';

class ProjectsTab extends ConsumerWidget {
  const ProjectsTab({super.key, required this.courseId});

  final int courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncItemList(
      value: ref.watch(courseProjectsProvider(courseId)),
      emptyIcon: Icons.folder_open_outlined,
      emptyMessage: AppStrings.of(context).noProjects,
      itemBuilder: (context, item) => ProjectTile(item: item),
    );
  }
}
