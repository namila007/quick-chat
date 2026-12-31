import 'package:flutter/services.dart';

/// Receives the number typed on the home-screen widget from the native side.
class WidgetNumberService {
  WidgetNumberService([
    this._channel = const MethodChannel('quick_chat/widget'),
  ]);

  final MethodChannel _channel;

  /// Digits the app was launched with, or null.
  Future<String?> initialNumber() async {
    try {
      return await _channel.invokeMethod<String>('getInitialNumber');
    } on MissingPluginException {
      return null; // platform without a widget (yet)
    }
  }

  void listen(void Function(String digits) onNumber) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onNumber') onNumber(call.arguments as String);
    });
  }
}
