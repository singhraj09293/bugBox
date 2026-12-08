class MediaItem {
  final String uri;
  final String type;
  const MediaItem({required this.uri, required this.type});
}

class FeedbackEntry {
  final int? id;
  final String ownerEmail, name, email, contact, issue, description, deviceInfo;
  final DateTime createdAt;
  final List<MediaItem> media;

  const FeedbackEntry({
    this.id,
    required this.ownerEmail,
    required this.name,
    required this.email,
    required this.contact,
    required this.issue,
    required this.description,
    required this.deviceInfo,
    required this.createdAt,
    this.media = const [],
  });
}