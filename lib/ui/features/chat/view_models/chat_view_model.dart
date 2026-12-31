import 'package:flutter/foundation.dart';

import 'package:quick_chat/data/services/whatsapp_service.dart';
import 'package:quick_chat/data/services/widget_number_service.dart';
import 'package:quick_chat/domain/models/phone_number.dart';

enum ChatMessage { invalid, openFailed }

class ChatViewModel extends ChangeNotifier {
  ChatViewModel({required this._whatsApp, required this._widgetNumber});

  final WhatsAppService _whatsApp;
  final WidgetNumberService _widgetNumber;

  String _text = '';
  PhoneNumber _number = PhoneNumber.parse('');
  bool _submitted = false;
  bool _openFailed = false;

  String get text => _text;
  bool get canOpen => _number.isValid;

  ChatMessage? get message {
    if (_openFailed) return ChatMessage.openFailed;
    final status = _number.status;
    // 1-6 digits may still be on their way; only nag after a submit.
    final invalid =
        status == PhoneStatus.invalid ||
        (status == PhoneStatus.tooShort && _submitted);
    return invalid ? ChatMessage.invalid : null;
  }

  Future<void> init() async {
    _widgetNumber.listen(_fromWidget);
    final initial = await _widgetNumber.initialNumber();
    // Don't overwrite what the user already started typing.
    if (initial != null && _text.isEmpty) _fromWidget(initial);
  }

  void setText(String text) {
    if (text == _text) return;
    _text = text;
    _number = PhoneNumber.parse(text);
    _submitted = false;
    _openFailed = false;
    notifyListeners();
  }

  Future<void> open() async {
    if (!canOpen) {
      _submitted = true;
      notifyListeners();
      return;
    }
    final number = _number;
    final opened = await _whatsApp.open(number.link);
    // The text may have changed meanwhile; the result is about the old number.
    if (!identical(number, _number)) return;
    _openFailed = !opened;
    notifyListeners();
  }

  void _fromWidget(String digits) {
    if (digits.isNotEmpty) setText('+$digits');
  }
}
