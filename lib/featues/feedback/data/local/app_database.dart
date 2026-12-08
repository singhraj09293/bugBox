import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';
part 'app_database.g.dart';


@DriftDatabase(tables: [Feedbacks, MediaFiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'bugbox'));

  @override
  int get schemaVersion => 1;
}
