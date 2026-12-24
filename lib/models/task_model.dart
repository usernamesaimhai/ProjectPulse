class TaskModel {
  final int? id;
  final int sprintId;
  final String title;
  final String description;
  final String priority; // Low, Medium, High
  final String status; // To Do, In Progress, Done
  final double loggedHours;
  final String createdAt;

  TaskModel({
    this.id,
    required this.sprintId,
    required this.title,
    this.description = '',
    this.priority = 'Medium',
    this.status = 'To Do',
    this.loggedHours = 0.0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sprint_id': sprintId,
      'title': title,
      'description': description,
      'priority': priority,
      'status': status,
      'logged_hours': loggedHours,
      'created_at': createdAt,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      sprintId: map['sprint_id'],
      title: map['title'],
      description: map['description'] ?? '',
      priority: map['priority'] ?? 'Medium',
      status: map['status'] ?? 'To Do',
      loggedHours: (map['logged_hours'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['created_at'],
    );
  }
}
