import 'package:flutter/services.dart';

class SecureScreen {
  static const _ch = MethodChannel('cypherghost/secure');

  static Future<void> set(bool on) async {
    try {
      await _ch.invokeMethod('setSecure', on);
    } catch (_) {}
  }
}
