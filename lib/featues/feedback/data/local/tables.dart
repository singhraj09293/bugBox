import 'package:drift/drift.dart';

@DataClassName('FeedbackRow')
class Feedbacks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get ownerEmail => text()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get contact => text()();
  TextColumn get issue => text()();
  TextColumn get description => text()();
  TextColumn get deviceInfo => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('MediaRow')
class MediaFiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get feedbackId => integer().references(Feedbacks, #id)();
  TextColumn get uri => text()();
  TextColumn get type => text()(); // 'image' or 'video'
}