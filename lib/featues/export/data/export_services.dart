import 'package:bug_box/featues/export/data/download_service.dart';
import 'package:intl/intl.dart';
import '../../feedback/domain/feedback_repository.dart';
import 'csv_builder.dart';


class ExportService {
  final FeedbackRepository _repo;
  final DownloadsService _downloads;
  final CsvBuilder _builder = CsvBuilder();
  ExportService(this._repo, this._downloads);

  Future<String?> exportAll() async {
    final entries = await _repo.getAllFeedback();
    if (entries.isEmpty) return null;
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return _downloads.saveCsv('bugbox_feedback_$stamp.csv', _builder.build(entries));
  }
}