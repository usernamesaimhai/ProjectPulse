class SprintModel {
  final int? id;
  final int projectId;
  final String title;
  final String status; // Planned, Active, Completed
  final String? startDate;
  final String? endDate;

  SprintModel({
    this.id,
    required this.projectId,
    required this.title,
    this.status = 'Planned',
    this.startDate,
    this.endDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'title': title,
      'status': status,
      'start_date': startDate,
      'end_date': endDate,
    };
  }

  factory SprintModel.fromMap(Map<String, dynamic> map) {
    return SprintModel(
      id: map['id'],
      projectId: map['project_id'],
      title: map['title'],
      status: map['status'] ?? 'Planned',
      startDate: map['start_date'],
      endDate: map['end_date'],
    );
  }
}
