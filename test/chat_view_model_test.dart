import 'package:flutter_test/flutter_test.dart';
import 'package:quick_chat/ui/features/chat/view_models/chat_view_model.dart';

import 'fakes.dart';

void main() {
  late FakeWhatsApp whatsApp;
  late FakeWidgetNumber widget;
  late ChatViewModel vm;

  setUp(() {
    whatsApp = FakeWhatsApp();
    widget = FakeWidgetNumber();
    vm = ChatViewModel(whatsApp: whatsApp, widgetNumber: widget);
  });

  test('starts empty: cannot open, no message', () {
    expect(vm.text, '');
    expect(vm.canOpen, isFalse);
    expect(vm.message, isNull);
  });

  test('valid number enables open', () {
    vm.setText('+94 77 123 4567');
    expect(vm.canOpen, isTrue);
    expect(vm.message, isNull);
  });

  test('1-6 digits: no nagging until submit, then invalid', () async {
    vm.setText('+9477');
    expect(vm.canOpen, isFalse);
    expect(vm.message, isNull);
    await vm.open();
    expect(vm.message, ChatMessage.invalid);
    expect(whatsApp.opened, isEmpty);
    vm.setText('+94771');
    expect(vm.message, isNull);
  });

  test('forbidden characters and bad numbers are invalid at once', () {
    for (final s in ['abc', '0771234567', '1234567890123456']) {
      vm.setText(s);
      expect(vm.message, ChatMessage.invalid, reason: s);
      expect(vm.canOpen, isFalse, reason: s);
    }
  });

  test('open sends the wa.me link', () async {
    vm.setText('+94 77 123 4567');
    await vm.open();
    expect(whatsApp.opened, [Uri.parse('https://wa.me/94771234567')]);
    expect(vm.message, isNull);
  });

  test('failed open shows message, editing clears it', () async {
    whatsApp.result = false;
    vm.setText('+94771234567');
    await vm.open();
    expect(vm.message, ChatMessage.openFailed);
    vm.setText('+9477123456');
    expect(vm.message, isNull);
  });

  test('a failure for a number edited meanwhile is not shown', () async {
    whatsApp.result = false;
    vm.setText('+94771234567');
    final opening = vm.open();
    vm.setText('+14155550123');
    await opening;
    expect(vm.message, isNull);
  });

  test('init takes the widget number as +digits', () async {
    widget.initial = '94771234567';
    await vm.init();
    expect(vm.text, '+94771234567');
    expect(vm.canOpen, isTrue);
  });

  test('init leaves the field alone for an empty widget number', () async {
    widget.initial = '';
    await vm.init();
    expect(vm.text, '');
    widget.initial = null;
    await vm.init();
    expect(vm.text, '');
  });

  test('init does not overwrite text typed first', () async {
    vm.setText('+1415');
    widget.initial = '94771234567';
    await vm.init();
    expect(vm.text, '+1415');
  });

  test('number arriving while running replaces the text', () async {
    await vm.init();
    widget.onNumber!('14155550123');
    expect(vm.text, '+14155550123');
    widget.onNumber!('');
    expect(vm.text, '+14155550123');
  });
}
