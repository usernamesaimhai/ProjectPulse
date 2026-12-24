import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../core/database/db_helper.dart';
import '../models/project_model.dart';
import '../models/sprint_model.dart';
import '../models/task_model.dart';

class ProjectStats {
  final int totalTasks;
  final int completedTasks;
  final double totalHours;
  final int sprintCount;

  ProjectStats({
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.totalHours = 0.0,
    this.sprintCount = 0,
  });

  double get progress => totalTasks == 0 ? 0.0 : completedTasks / totalTasks;
}

class ProjectProvider extends ChangeNotifier {
  final DBHelper _dbHelper = DBHelper();

  List<ProjectModel> _projects = [];
  final Map<int, ProjectStats> _projectStats = {};
  final Map<int, List<SprintModel>> _sprintsByProject = {};
  final Map<int, List<TaskModel>> _tasksBySprint = {};

  bool _isLoading = false;
  ThemeMode _themeMode = ThemeMode.dark;
  Color _accentColor = const Color(0xFF6366F1);
  int? _selectedProjectId;

  bool autoPauseTimer = true;
  bool twoHourReminder = true;
  bool deadlineReminders = true;
  bool sprintEndAlerts = true;
  bool showPriorityOnCard = true;
  bool showNotesOnCard = true;

  List<ProjectModel> get projects => _projects;
  Map<int, ProjectStats> get projectStats => _projectStats;
  bool get isLoading => _isLoading;
  ThemeMode get themeMode => _themeMode;
  Color get accentColor => _accentColor;
  int? get selectedProjectId => _selectedProjectId;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setAccentColor(Color color) {
    _accentColor = color;
    notifyListeners();
  }

  void selectProject(int projectId) {
    _selectedProjectId = projectId;
    notifyListeners();
  }

  void updatePreferences({
    bool? autoPause,
    bool? twoHourAlert,
    bool? deadlines,
    bool? sprintAlerts,
    bool? showPriority,
    bool? showNotes,
  }) {
    if (autoPause != null) autoPauseTimer = autoPause;
    if (twoHourAlert != null) twoHourReminder = twoHourAlert;
    if (deadlines != null) deadlineReminders = deadlines;
    if (sprintAlerts != null) sprintEndAlerts = sprintAlerts;
    if (showPriority != null) showPriorityOnCard = showPriority;
    if (showNotes != null) showNotesOnCard = showNotes;
    notifyListeners();
  }

  int get totalActiveSprints =>
      _projectStats.values.fold(0, (sum, s) => sum + s.sprintCount);

  int get totalAllTasks =>
      _projectStats.values.fold(0, (sum, s) => sum + s.totalTasks);

  int get totalDoneTasks =>
      _projectStats.values.fold(0, (sum, s) => sum + s.completedTasks);

  double get totalLoggedHours =>
      _projectStats.values.fold(0.0, (sum, s) => sum + s.totalHours);

  List<SprintModel> getSprints(int projectId) =>
      _sprintsByProject[projectId] ?? [];

  List<TaskModel> getTasks(int sprintId) => _tasksBySprint[sprintId] ?? [];

  Future<void> fetchProjects() async {
    _isLoading = true;
    notifyListeners();

    final db = await _dbHelper.database;
    final maps = await db.query('projects', orderBy: 'id DESC');
    _projects = maps.map((m) => ProjectModel.fromMap(m)).toList();

    if (_projects.isNotEmpty &&
        (_selectedProjectId == null ||
            !_projects.any((p) => p.id == _selectedProjectId))) {
      _selectedProjectId = _projects.first.id;
    }

    for (final project in _projects) {
      if (project.id != null) {
        await _refreshProjectStats(project.id!);
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _refreshProjectStats(int projectId) async {
    final db = await _dbHelper.database;
    final sprints = await db.query(
      'sprints',
      where: 'project_id = ?',
      whereArgs: [projectId],
    );

    int totalTasks = 0;
    int completedTasks = 0;
    double totalHours = 0.0;

    for (final s in sprints) {
      final sprintId = s['id'] as int;
      final tasks = await db.query(
        'tasks',
        where: 'sprint_id = ?',
        whereArgs: [sprintId],
      );
      totalTasks += tasks.length;
      for (final t in tasks) {
        if (t['status'] == 'Done') completedTasks++;
        totalHours += (t['logged_hours'] as num?)?.toDouble() ?? 0.0;
      }
    }

    _projectStats[projectId] = ProjectStats(
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      totalHours: totalHours,
      sprintCount: sprints.length,
    );
  }

  Future<void> addProject(String title, String description) async {
    final db = await _dbHelper.database;
    final projectId = await db.insert(
      'projects',
      ProjectModel(
        title: title,
        description: description,
        createdAt: DateTime.now().toIso8601String(),
      ).toMap(),
    );

    await db.insert(
      'sprints',
      SprintModel(
        projectId: projectId,
        title: 'Sprint 1: MVP & Core',
        status: 'Active',
        startDate: DateTime.now().toIso8601String(),
      ).toMap(),
    );

    _selectedProjectId = projectId;
    await fetchProjects();
  }

  Future<void> deleteProject(int projectId) async {
    final db = await _dbHelper.database;
    await db.delete('projects', where: 'id = ?', whereArgs: [projectId]);
    _projectStats.remove(projectId);
    _sprintsByProject.remove(projectId);
    if (_selectedProjectId == projectId) _selectedProjectId = null;
    await fetchProjects();
  }

  Future<void> fetchSprintsForProject(int projectId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'sprints',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'id ASC',
    );
    _sprintsByProject[projectId] = maps
        .map((m) => SprintModel.fromMap(m))
        .toList();
    notifyListeners();
  }

  Future<void> addSprint(int projectId, String title, String status) async {
    final db = await _dbHelper.database;
    await db.insert(
      'sprints',
      SprintModel(
        projectId: projectId,
        title: title,
        status: status,
        startDate: DateTime.now().toIso8601String(),
      ).toMap(),
    );
    await fetchSprintsForProject(projectId);
    await _refreshProjectStats(projectId);
    notifyListeners();
  }

  Future<void> fetchTasksForSprint(int sprintId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'tasks',
      where: 'sprint_id = ?',
      whereArgs: [sprintId],
      orderBy: 'id DESC',
    );
    _tasksBySprint[sprintId] = maps.map((m) => TaskModel.fromMap(m)).toList();
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> fetchAllTimeLogs() async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
      SELECT tasks.id, tasks.title AS task_title, tasks.priority, tasks.status,
             tasks.logged_hours, sprints.title AS sprint_title, projects.title AS project_title
      FROM tasks
      INNER JOIN sprints ON tasks.sprint_id = sprints.id
      INNER JOIN projects ON sprints.project_id = projects.id
      ORDER BY tasks.logged_hours DESC, tasks.id DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> fetchAllSprintsOverview() async {
    final db = await _dbHelper.database;
    return await db.rawQuery('''
      SELECT sprints.*, projects.title AS project_title
      FROM sprints
      INNER JOIN projects ON sprints.project_id = projects.id
      ORDER BY sprints.id DESC
    ''');
  }

  Future<void> addTask({
    required int projectId,
    required int sprintId,
    required String title,
    required String description,
    required String priority,
  }) async {
    final db = await _dbHelper.database;
    await db.insert(
      'tasks',
      TaskModel(
        sprintId: sprintId,
        title: title,
        description: description,
        priority: priority,
        status: 'To Do',
        loggedHours: 0.0,
        createdAt: DateTime.now().toIso8601String(),
      ).toMap(),
    );
    await fetchTasksForSprint(sprintId);
    await _refreshProjectStats(projectId);
    notifyListeners();
  }

  Future<void> updateTaskStatus({
    required int projectId,
    required int sprintId,
    required int taskId,
    required String newStatus,
  }) async {
    final db = await _dbHelper.database;
    await db.update(
      'tasks',
      {'status': newStatus},
      where: 'id = ?',
      whereArgs: [taskId],
    );
    await fetchTasksForSprint(sprintId);
    await _refreshProjectStats(projectId);
    notifyListeners();
  }

  Future<void> logTaskHours({
    required int projectId,
    required int sprintId,
    required int taskId,
    required double hoursToAdd,
  }) async {
    final db = await _dbHelper.database;
    final res = await db.query('tasks', where: 'id = ?', whereArgs: [taskId]);
    if (res.isNotEmpty) {
      final current = (res.first['logged_hours'] as num?)?.toDouble() ?? 0.0;
      await db.update(
        'tasks',
        {'logged_hours': current + hoursToAdd},
        where: 'id = ?',
        whereArgs: [taskId],
      );
      await fetchTasksForSprint(sprintId);
      await _refreshProjectStats(projectId);
      notifyListeners();
    }
  }

  Future<void> deleteTask({
    required int projectId,
    required int sprintId,
    required int taskId,
  }) async {
    final db = await _dbHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [taskId]);
    await fetchTasksForSprint(sprintId);
    await _refreshProjectStats(projectId);
    notifyListeners();
  }

  Future<String> exportBackupJson() async {
    final db = await _dbHelper.database;
    final projects = await db.query('projects');
    final sprints = await db.query('sprints');
    final tasks = await db.query('tasks');

    return const JsonEncoder.withIndent('  ').convert({
      'app': 'ProjectPulse',
      'exported_at': DateTime.now().toIso8601String(),
      'projects': projects,
      'sprints': sprints,
      'tasks': tasks,
    });
  }

  Future<String> exportTasksCsv() async {
    final logs = await fetchAllTimeLogs();
    final buffer = StringBuffer(
      'Project,Sprint,Task,Priority,Status,Logged_Hours\n',
    );
    for (final row in logs) {
      buffer.writeln(
        '"${row['project_title']}","${row['sprint_title']}","${row['task_title']}",${row['priority']},${row['status']},${row['logged_hours']}',
      );
    }
    return buffer.toString();
  }

  Future<void> restoreBackupJson(String rawJson) async {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.delete('tasks');
      await txn.delete('sprints');
      await txn.delete('projects');

      for (final p in (decoded['projects'] as List<dynamic>? ?? [])) {
        await txn.insert('projects', Map<String, dynamic>.from(p));
      }
      for (final s in (decoded['sprints'] as List<dynamic>? ?? [])) {
        await txn.insert('sprints', Map<String, dynamic>.from(s));
      }
      for (final t in (decoded['tasks'] as List<dynamic>? ?? [])) {
        await txn.insert('tasks', Map<String, dynamic>.from(t));
      }
    });

    await fetchProjects();
  }

  Future<void> seedDemoWorkspace() async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toIso8601String();

    final p1 = await db.insert('projects', {
      'title': 'CyberLens Deepfake Forensics',
      'description': 'Multi-modal audio/video verification & FastAPI pipeline',
      'created_at': now,
      'is_archived': 0,
    });

    final s1 = await db.insert('sprints', {
      'project_id': p1,
      'title': 'Sprint 1: Frame & Audio Extraction',
      'status': 'Active',
      'start_date': now,
    });

    await db.insert('tasks', {
      'sprint_id': s1,
      'title': 'Integrate OpenCV face-crop extractor',
      'description': 'Extract 30 FPS facial tensors for XceptionNet',
      'priority': 'High',
      'status': 'Done',
      'logged_hours': 4.5,
      'created_at': now,
    });

    await db.insert('tasks', {
      'sprint_id': s1,
      'title': 'Build wav2vec 2.0 spectrogram endpoint',
      'description': 'FastAPI async inference route',
      'priority': 'High',
      'status': 'In Progress',
      'logged_hours': 3.0,
      'created_at': now,
    });

    await db.insert('tasks', {
      'sprint_id': s1,
      'title': 'Design Grad-CAM heatmap overlay UI',
      'description': 'React dashboard confidence gauge',
      'priority': 'Medium',
      'status': 'To Do',
      'logged_hours': 0.0,
      'created_at': now,
    });

    _selectedProjectId = p1;
    await fetchProjects();
  }

  Future<void> clearAllData() async {
    final db = await _dbHelper.database;
    await db.delete('tasks');
    await db.delete('sprints');
    await db.delete('projects');
    _projectStats.clear();
    _sprintsByProject.clear();
    _tasksBySprint.clear();
    _selectedProjectId = null;
    await fetchProjects();
  }
}
