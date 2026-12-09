import 'package:csv/csv.dart';
import '../../feedback/domain/feedback_entry.dart';

class CsvBuilder {
  String build(List<FeedbackEntry> entries) {
    final rows = <List<dynamic>>[
      ['Device Owner', 'User Details', 'Bug/Issue', 'User Device', 'Description and Media Links'],
      for (final e in entries)
        [
          _safe(e.ownerEmail),
          _safe('${e.name} | ${e.email} | ${e.contact}'),
          _safe(e.issue),
          _safe(e.deviceInfo),
          _safe(e.description +
              (e.media.isEmpty ? '' : '\nMedia: ${e.media.map((m) => m.uri).join(', ')}')),
        ],
    ];
    return csv.encode(rows);
  }

  String _safe(String v) =>
      RegExp(r'^[=+\-@\t\r]').hasMatch(v) ? "'$v" : v;
}