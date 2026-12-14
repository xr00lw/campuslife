import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../models/project_item.dart';
import '../notifications/local_notification_service.dart';

/// A phase to create together with a new project.
class PhaseDraft {
  const PhaseDraft({
    required this.title,
    required this.deadline,
    this.tasks = const [],
    this.description,
  });

  final String title;
  final DateTime deadline;
  final List<String> tasks;
  final String? description;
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

    return query.watch().asyncMap((rows) async {
      final phaseIds = rows
          .map((row) => row.readTableOrNull(phases)?.id)
          .whereType<int>()
          .toSet();
      final descriptions = <int, String>{};
      for (final phaseId in phaseIds) {
        final metadata = await _db.customSelect(
          'SELECT description FROM campuslife_phase_metadata WHERE phase_id = ?',
          variables: [Variable.withInt(phaseId)],
        ).get();
        if (metadata.isNotEmpty) {
          final value = metadata.first.readNullable<String>('description');
          if (value != null) descriptions[phaseId] = value;
        }
      }
      final builders = <int, _ProjectBuilder>{};
      for (final row in rows) {
        final project = row.readTable(projects);
        final builder =
            builders.putIfAbsent(project.id, () => _ProjectBuilder(project));

        final phase = row.readTableOrNull(phases);
        if (phase == null) continue;
        final phaseBuilder = builder.phases.putIfAbsent(
          phase.id, () => (phase, <ProjectTask>[], descriptions[phase.id]),
        );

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
        await LocalNotificationService.instance.scheduleAt(
          id: 300000 + phaseId,
          title: 'Project phase deadline: ${phase.title}',
          body: 'A project phase deadline is approaching.',
          reminderAt: phase.deadline.subtract(const Duration(days: 1)),
        );
        if (phase.description != null && phase.description!.trim().isNotEmpty) {
          await _db.customStatement(
            'INSERT OR REPLACE INTO campuslife_phase_metadata(phase_id, description) VALUES (?, ?)',
            [phaseId, phase.description!.trim()],
          );
        }
        for (final task in phase.tasks) {
          await _db.into(_db.projectTasks).insert(
                ProjectTasksCompanion.insert(phaseId: phaseId, title: task),
              );
        }
      }
    });
  }

  Future<void> deleteProject(int projectId) async {
    final phaseIds = await (_db.select(_db.projectPhases)
          ..where((phase) => phase.projectId.equals(projectId)))
        .get();
    for (final phase in phaseIds) {
      await LocalNotificationService.instance.cancel(300000 + phase.id);
    }
    await _db.customStatement(
      'DELETE FROM campuslife_phase_metadata WHERE phase_id IN (SELECT id FROM project_phases WHERE project_id = ?)',
      [projectId],
    );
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

      final phase = await (_db.select(_db.projectPhases)
            ..where((p) => p.id.equals(task.phaseId)))
          .getSingle();
      final completed = siblings.every((t) => t.isCompleted);
      await (_db.update(_db.projectPhases)
            ..where((p) => p.id.equals(task.phaseId)))
          .write(ProjectPhasesCompanion(isCompleted: Value(completed)));
      if (completed) {
        await LocalNotificationService.instance.cancel(300000 + phase.id);
      } else {
        await LocalNotificationService.instance.scheduleAt(
          id: 300000 + phase.id,
          title: 'Project phase deadline: ${phase.title}',
          body: 'A project phase deadline is approaching.',
          reminderAt: phase.deadline.subtract(const Duration(days: 1)),
        );
      }
    });
  }
}

class _ProjectBuilder {
  _ProjectBuilder(this.project);

  final Project project;
  final Map<int, (ProjectPhase, List<ProjectTask>, String?)> phases = {};

  ProjectItem build() {
    return ProjectItem(
      project: project,
      phases: [
        for (final (phase, tasks, description) in phases.values)
          PhaseItem(phase: phase, tasks: tasks, description: description),
      ],
    );
  }
}

final projectRepositoryProvider = Provider<ProjectRepository>(
  (ref) => ProjectRepository(ref.watch(databaseProvider)),
);
