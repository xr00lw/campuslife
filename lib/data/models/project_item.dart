import '../database/app_database.dart';

/// A project phase with its tasks.
class PhaseItem {
  const PhaseItem({required this.phase, required this.tasks, this.description});

  final ProjectPhase phase;
  final List<ProjectTask> tasks;
  final String? description;
}

/// A multi-phase project.
class ProjectItem {
  const ProjectItem({required this.project, required this.phases});

  final Project project;

  /// Ordered by phase number.
  final List<PhaseItem> phases;

  int get totalTasks =>
      phases.fold(0, (sum, phase) => sum + phase.tasks.length);

  int get doneTasks => phases.fold(
        0,
        (sum, phase) => sum + phase.tasks.where((t) => t.isCompleted).length,
      );

  double get progress => totalTasks == 0 ? 0 : doneTasks / totalTasks;
}
