// P10 – Duyuru modeli

/// Herkese açık duyuru (API'de `DtoAnnouncement`).
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.authorName,
    required this.publishedAt,
    this.updatedAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
    id: json['id'] as int,
    title: json['title'] as String,
    body: json['body'] as String,
    authorName: json['authorName'] as String,
    publishedAt: DateTime.parse(json['publishedAt'] as String),
    updatedAt: switch (json['updatedAt']) {
      final String time => DateTime.parse(time),
      _ => null,
    },
  );

  final int id;
  final String title;

  /// Çok satırlı olabilir.
  final String body;
  final String authorName;
  final DateTime publishedAt;

  /// Hiç düzenlenmediyse null.
  final DateTime? updatedAt;

  bool get isEdited => updatedAt != null;
}
