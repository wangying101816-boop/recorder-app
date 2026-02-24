class Recording {
  final String id;
  final String filePath;
  String title;
  final int durationSeconds;
  final DateTime createdAt;
  String? categoryId;
  String? transcript;
  String? summary;

  Recording({
    required this.id,
    required this.filePath,
    required this.title,
    required this.durationSeconds,
    required this.createdAt,
    this.categoryId,
    this.transcript,
    this.summary,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'filePath': filePath,
        'title': title,
        'durationSeconds': durationSeconds,
        'createdAt': createdAt.toIso8601String(),
        'categoryId': categoryId,
        'transcript': transcript,
        'summary': summary,
      };

  factory Recording.fromJson(Map<String, dynamic> json) => Recording(
        id: json['id'] as String,
        filePath: json['filePath'] as String,
        title: json['title'] as String,
        durationSeconds: json['durationSeconds'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
        categoryId: json['categoryId'] as String?,
        transcript: json['transcript'] as String?,
        summary: json['summary'] as String?,
      );

  Recording copyWith({
    String? title,
    String? categoryId,
    String? transcript,
    String? summary,
  }) =>
      Recording(
        id: id,
        filePath: filePath,
        title: title ?? this.title,
        durationSeconds: durationSeconds,
        createdAt: createdAt,
        categoryId: categoryId ?? this.categoryId,
        transcript: transcript ?? this.transcript,
        summary: summary ?? this.summary,
      );
}
