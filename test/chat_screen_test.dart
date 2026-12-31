import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quick_chat/data/services/widget_number_service.dart';
import 'package:quick_chat/main.dart';
import 'package:quick_chat/ui/features/chat/view_models/chat_view_model.dart';

import 'fakes.dart';

const _invalid = 'Enter 7 to 15 digits, including the country code';
const _openFailed = "Couldn't open WhatsApp. Try again.";
const _help = 'Include the country code, e.g. +94 77 123 4567';
const _channel = MethodChannel('quick_chat/widget');

void main() {
  late FakeWhatsApp whatsApp;
  late ChatViewModel vm;

  setUp(() {
    whatsApp = FakeWhatsApp();
    vm = ChatViewModel(whatsApp: whatsApp, widgetNumber: FakeWidgetNumber());
  });

  Future<void> pumpApp(WidgetTester tester, [ChatViewModel? model]) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(QuickChatApp(viewModel: model ?? vm));
    await tester.pump();
  }

  bool openEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

  String fieldText(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  testWidgets('empty: label, focused field, help text, Open disabled', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Quick Chat'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text(_help), findsOneWidget);
    expect(find.text(_invalid), findsNothing);
    expect(openEnabled(tester), isFalse);
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.focusNode.hasFocus, isTrue);
    expect(editable.keyboardType, TextInputType.phone);
  });

  testWidgets('ready: pasted number enables Open, tap opens link', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), '+94 77-123 4567');
    await tester.pump();
    expect(openEnabled(tester), isTrue);
    expect(find.text(_help), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(whatsApp.opened, [Uri.parse('https://wa.me/94771234567')]);
    expect(find.text(_openFailed), findsNothing);
  });

  testWidgets('invalid: message replaces help text, Open disabled', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(find.text(_invalid), findsOneWidget);
    expect(find.text(_help), findsNothing);
    expect(openEnabled(tester), isFalse);
  });

  testWidgets('short number: message only after keyboard submit', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), '+9477');
    await tester.pump();
    expect(find.text(_invalid), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text(_invalid), findsOneWidget);
  });

  testWidgets('could not open: message replaces help, editing clears it', (
    tester,
  ) async {
    whatsApp.result = false;
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), '+94771234567');
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text(_openFailed), findsOneWidget);
    expect(find.text(_help), findsNothing);
    await tester.enterText(find.byType(TextField), '+9477123456');
    await tester.pump();
    expect(find.text(_openFailed), findsNothing);
    expect(find.text(_help), findsOneWidget);
  });

  testWidgets('2x text with keyboard: no overflow, Open above keyboard', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await pumpApp(tester);
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text(_invalid), findsOneWidget);
    final open = tester.getRect(find.byType(FilledButton));
    expect(open.bottom, lessThanOrEqualTo(844 - 300));
    expect(open.height, greaterThanOrEqualTo(48));
  });

  group('number from the widget', () {
    late List<MethodCall> calls;

    setUp(() {
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            calls.add(call);
            return '94771234567';
          });
    });

    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, null),
    );

    testWidgets('at start fills the field; while running replaces it', (
      tester,
    ) async {
      final model = ChatViewModel(
        whatsApp: whatsApp,
        widgetNumber: WidgetNumberService(),
      );
      await model.init();
      await pumpApp(tester, model);
      expect(calls.single.method, 'getInitialNumber');
      expect(fieldText(tester), '+94771234567');
      expect(openEnabled(tester), isTrue);

      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'quick_chat/widget',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('onNumber', '14155550123'),
        ),
        (_) {},
      );
      await tester.pump();
      expect(fieldText(tester), '+14155550123');
    });
  });
}
