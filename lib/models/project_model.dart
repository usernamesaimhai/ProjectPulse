class ProjectModel {
  final int? id;
  final String title;
  final String description;
  final String createdAt;
  final int isArchived;

  ProjectModel({
    this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    this.isArchived = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'created_at': createdAt,
      'is_archived': isArchived,
    };
  }

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      createdAt: map['created_at'],
      isArchived: map['is_archived'] ?? 0,
    );
  }
}
