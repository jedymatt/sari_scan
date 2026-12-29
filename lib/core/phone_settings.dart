import 'package:flutter/services.dart';

const _channel = MethodChannel('dev.jedymatt.sari_scan/settings');

/// Opens this app's page in the phone's settings, where permissions live.
Future<void> openPhoneSettings() => _channel.invokeMethod('openAppSettings');
