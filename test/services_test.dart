import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quick_chat/data/services/whatsapp_service.dart';
import 'package:quick_chat/data/services/widget_number_service.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  group('WhatsAppService', () {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final link = Uri.parse('https://wa.me/94771234567');

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('opens the link outside the app', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return true;
      });

      expect(await WhatsAppService().open(link), isTrue);
      expect(calls.single.method, 'launch');
      expect(calls.single.arguments['url'], '$link');
      expect(calls.single.arguments['useWebView'], isFalse);
      expect(calls.single.arguments['useSafariVC'], isFalse);
    });

    test('returns false when nothing can open the link', () async {
      messenger.setMockMethodCallHandler(channel, (_) async => false);
      expect(await WhatsAppService().open(link), isFalse);
    });

    test('returns false instead of throwing', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'ACTIVITY_NOT_FOUND'),
      );
      expect(await WhatsAppService().open(link), isFalse);
    });
  });

  test('no initial number on a platform without the widget', () async {
    expect(await WidgetNumberService().initialNumber(), isNull);
  });
}
