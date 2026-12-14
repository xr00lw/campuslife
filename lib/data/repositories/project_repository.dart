import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../models/project_item.dart';

/// A phase to create together with a new project.
class PhaseDraft {
  const PhaseDraft({
    required this.title,
    required this.deadline,
    this.tasks = const [],
  });

  final String title;
  final DateTime deadline;
  final List<String> tasks;
}

class ProjectRepository {
  ProjectRepository(this._db);

  final AppDatabase _db;

  /// Projects of a course with their phases and tasks.
  Stream<List<ProjectItem>> watchByCourse(int courseId) {
    final projects = _db.projects;
    final phases = _db.projectPhases;
    final tasks = _db.projectTasks;

    final query = _db.select(projects).join([
      leftOuterJoin(phases, phases.projectId.equalsExp(projects.id)),
      leftOuterJoin(tasks, tasks.phaseId.equalsExp(phases.id)),
    ])
      ..where(projects.courseId.equals(courseId))
      ..orderBy([
        OrderingTerm.asc(projects.id),
        OrderingTerm.asc(phases.phaseNumber),
        OrderingTerm.asc(tasks.id),
      ]);

    return query.watch().map((rows) {
      final builders = <int, _ProjectBuilder>{};
      for (final row in rows) {
        final project = row.readTable(projects);
        final builder =
            builders.putIfAbsent(project.id, () => _ProjectBuilder(project));

        final phase = row.readTableOrNull(phases);
        if (phase == null) continue;
        final phaseBuilder = builder.phases.putIfAbsent(phase.id, () => (phase, <ProjectTask>[]));

        final task = row.readTableOrNull(tasks);
        if (task != null) phaseBuilder.$2.add(task);
      }
      return [for (final builder in builders.values) builder.build()];
    });
  }

  /// Creates a project with numbered phases and their tasks.
  Future<void> addProject({
    required int courseId,
    required String title,
    String? description,
    required List<PhaseDraft> phases,
  }) {
    return _db.transaction(() async {
      final projectId = await _db.into(_db.projects).insert(
            ProjectsCompanion.insert(
              courseId: courseId,
              title: title,
              description: Value(description),
            ),
          );
      for (var i = 0; i < phases.length; i++) {
        final phase = phases[i];
        final phaseId = await _db.into(_db.projectPhases).insert(
              ProjectPhasesCompanion.insert(
                projectId: projectId,
                phaseNumber: i + 1,
                title: phase.title,
                deadline: phase.deadline,
              ),
            );
        for (final task in phase.tasks) {
          await _db.into(_db.projectTasks).insert(
                ProjectTasksCompanion.insert(phaseId: phaseId, title: task),
              );
        }
      }
    });
  }

  Future<void> deleteProject(int projectId) async {
    await (_db.delete(_db.projects)..where((p) => p.id.equals(projectId))).go();
  }

  /// Toggles a task and keeps its phase's completed flag in sync.
  Future<void> setTaskCompleted(int taskId, bool isCompleted) {
    return _db.transaction(() async {
      await (_db.update(_db.projectTasks)..where((t) => t.id.equals(taskId)))
          .write(ProjectTasksCompanion(isCompleted: Value(isCompleted)));

      final task = await (_db.select(_db.projectTasks)
            ..where((t) => t.id.equals(taskId)))
          .getSingle();
      final siblings = await (_db.select(_db.projectTasks)
            ..where((t) => t.phaseId.equals(task.phaseId)))
          .get();

      await (_db.update(_db.projectPhases)
            ..where((p) => p.id.equals(task.phaseId)))
          .write(
        ProjectPhasesCompanion(
          isCompleted: Value(siblings.every((t) => t.isCompleted)),
        ),
      );
    });
  }
}

class _ProjectBuilder {
  _ProjectBuilder(this.project);

  final Project project;
  final Map<int, (ProjectPhase, List<ProjectTask>)> phases = {};

  ProjectItem build() {
    return ProjectItem(
      project: project,
      phases: [
        for (final (phase, tasks) in phases.values)
          PhaseItem(phase: phase, tasks: tasks),
      ],
    );
  }
}

final projectRepositoryProvider = Provider<ProjectRepository>(
  (ref) => ProjectRepository(ref.watch(databaseProvider)),
);
