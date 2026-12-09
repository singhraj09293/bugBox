import 'dart:io';
import 'package:path_provider/path_provider.dart';

class MediaStorageService {
  /// Copies a picked file into the app's own folder and returns the new path.
  Future<String> saveCopy(String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final mediaDir = Directory('${dir.path}/media');
    if (!await mediaDir.exists()) await mediaDir.create(recursive: true);

    final ext = sourcePath.contains('.') ? sourcePath.split('.').last : 'bin';
    final target =
        '${mediaDir.path}/${DateTime.now().microsecondsSinceEpoch}.$ext';
    await File(sourcePath).copy(target);
    return target;
  }
}
