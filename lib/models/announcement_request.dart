// P13 – Duyuru yayınlama ve düzenleme isteği

/// `POST /announcements` ve `PUT /announcements/{id}` gövdesi (API'de
/// `DtoAnnouncementIU`).
class AnnouncementRequest {
  const AnnouncementRequest({required this.title, required this.body});

  final String title;

  /// Satır sonları olduğu gibi gider.
  final String body;

  Map<String, dynamic> toJson() => {'title': title, 'body': body};
}
