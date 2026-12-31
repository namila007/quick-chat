import 'package:quick_chat/data/services/whatsapp_service.dart';
import 'package:quick_chat/data/services/widget_number_service.dart';

class FakeWhatsApp implements WhatsAppService {
  bool result = true;
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri link) async {
    opened.add(link);
    return result;
  }
}

class FakeWidgetNumber implements WidgetNumberService {
  String? initial;
  void Function(String digits)? onNumber;

  @override
  Future<String?> initialNumber() async => initial;

  @override
  void listen(void Function(String digits) onNumber) =>
      this.onNumber = onNumber;
}
