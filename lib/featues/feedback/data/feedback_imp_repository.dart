import 'database_service.dart';
import 'local/app_database.dart';
import '../domain/feedback_entry.dart';
import '../domain/feedback_repository.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  final DatabaseService _service;
  FeedbackRepositoryImpl(this._service);

  @override
  Future<void> saveFeedback(FeedbackEntry e) {
    return _service.insertFeedbackWithMedia(
      FeedbacksCompanion.insert(
        ownerEmail: e.ownerEmail,
        name: e.name,
        email: e.email,
        contact: e.contact,
        issue: e.issue,
        description: e.description,
        deviceInfo: e.deviceInfo,
        createdAt: e.createdAt,
      ),
      e.media.map((m) => (m.uri, m.type)).toList(),
    );
  }

  @override
  Future<List<FeedbackEntry>> getAllFeedback() async {
    final rows = await _service.getFeedbacks();
    final result = <FeedbackEntry>[];
    for (final r in rows) {
      final media = await _service.getMediaFor(r.id);
      result.add(
        FeedbackEntry(
          id: r.id,
          ownerEmail: r.ownerEmail,
          name: r.name,
          email: r.email,
          contact: r.contact,
          issue: r.issue,
          description: r.description,
          deviceInfo: r.deviceInfo,
          createdAt: r.createdAt,
          media: media.map((m) => MediaItem(uri: m.uri, type: m.type)).toList(),
        ),
      );
    }
    return result;
  }
}
