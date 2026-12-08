import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  Future<String> describe() async {
    final info = await DeviceInfoPlugin().androidInfo;
    return '${info.manufacturer} ${info.model} (Android ${info.version.release})';
  }
}