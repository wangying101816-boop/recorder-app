class Reminder {
  final String id;
  final String recordingId;
  String title;
  final DateTime dueAt;
  final DateTime createdAt;

  Reminder({
    required this.id,
    required this.recordingId,
    required this.title,
    required this.dueAt,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'recordingId': recordingId,
        'title': title,
        'dueAt': dueAt.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['id'] as String,
        recordingId: json['recordingId'] as String,
        title: json['title'] as String,
        dueAt: DateTime.parse(json['dueAt'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
