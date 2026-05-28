class AnnouncementModel {
  final int id;
  final String title;
  final String body;
  final String priority;
  final bool isActive;
  final String? authorName;
  final DateTime createdAt;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    required this.priority,
    required this.isActive,
    this.authorName,
    required this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    final author = json['author'];
    return AnnouncementModel(
      id: json['id'],
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      priority: json['priority'] ?? 'NORMAL',
      isActive: json['isActive'] ?? true,
      authorName: author != null
          ? '${author['firstName']} ${author['lastName']}'
          : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
