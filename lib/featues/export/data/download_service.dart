import 'dart:convert';
import 'package:flutter/services.dart';

class DownloadsService {
  static const _channel = MethodChannel('bugbox/storage');

  Future<String> saveCsv(String fileName, String content) async {
    final bytes = Uint8List.fromList(utf8.encode(content));
    final path = await _channel
        .invokeMethod<String>('saveToDownloads', {'name': fileName, 'bytes': bytes});
    return path ?? fileName;
  }
}