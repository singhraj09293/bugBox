import 'feedback_entry.dart';

abstract class FeedbackRepository {
  Future<void> saveFeedback(FeedbackEntry entry);
  Future<List<FeedbackEntry>> getAllFeedback();
}
