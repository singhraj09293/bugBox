import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> authenticate() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      return await _auth.authenticate(
        localizedReason: 'Verify it\'s you to export feedback',
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false; // cancelled, locked out, or not available
    }
  }
}