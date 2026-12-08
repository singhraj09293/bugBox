import 'package:drift/drift.dart';
import 'local/app_database.dart';

class DatabaseService {
  final AppDatabase _db;
  DatabaseService(this._db);

  
  Future<void> insertFeedbackWithMedia(
      FeedbacksCompanion feedback, List<(String uri, String type)> media) {
    return _db.transaction(() async {
      final id = await _db.into(_db.feedbacks).insert(feedback);
      for (final m in media) {
        await _db.into(_db.mediaFiles).insert(
            MediaFilesCompanion.insert(feedbackId: id, uri: m.$1, type: m.$2));
      }
    });
  }

  Future<List<FeedbackRow>> getFeedbacks() =>
      (_db.select(_db.feedbacks)
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<MediaRow>> getMediaFor(int feedbackId) =>
      (_db.select(_db.mediaFiles)..where((t) => t.feedbackId.equals(feedbackId)))
          .get();
}