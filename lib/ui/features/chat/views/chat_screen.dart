import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:quick_chat/ui/core/theme.dart';
import 'package:quick_chat/ui/features/chat/view_models/chat_view_model.dart';
import 'package:quick_chat/ui/features/chat/views/dashed_border.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.viewModel});

  final ChatViewModel viewModel;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final _controller = TextEditingController(text: widget.viewModel.text);

  ChatViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_syncText);
  }

  // A number from the widget changes the view model, not the field.
  void _syncText() {
    if (_controller.text == _vm.text) return;
    _controller.value = TextEditingValue(
      text: _vm.text,
      selection: TextSelection.collapsed(offset: _vm.text.length),
    );
  }

  @override
  void dispose() {
    _vm.removeListener(_syncText);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final overlay = Theme.of(context).brightness == Brightness.light
        ? SystemUiOverlayStyle.dark
        : SystemUiOverlayStyle.light;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => Column(
              children: [
                Expanded(
                  child: _Content(vm: _vm, controller: _controller),
                ),
                _OpenButton(onPressed: _vm.canOpen ? _vm.open : null),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.vm, required this.controller});

  final ChatViewModel vm;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final ThemeData(textTheme: text, colorScheme: colors) = Theme.of(context);
    final invalid = vm.message == ChatMessage.invalid;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        Tokens.space24,
        Tokens.space24,
        Tokens.space24,
        Tokens.space16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Tokens.space12,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.space24),
            child: Semantics(
              header: true,
              child: Text('Quick Chat', style: text.bodyLarge),
            ),
          ),
          const ExcludeSemantics(child: Text('Phone number')),
          Semantics(
            label: 'Phone number',
            child: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              onChanged: vm.setText,
              onSubmitted: (_) => vm.open(),
              style: TextStyle(
                fontSize: 28,
                height: 1.2,
                color: colors.onSurface,
                letterSpacing: 0,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                hintText: '+ Country code and number',
                hintStyle: TextStyle(
                  fontSize: 17,
                  color: colors.onSurfaceVariant,
                ),
                filled: true,
                fillColor: colors.surfaceContainer,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: Tokens.space24,
                  vertical: 15, // 64 high with the 28 text
                ),
                enabledBorder: _border(colors.onSurface, invalid ? 2 : 1),
                focusedBorder: _border(colors.onSurface, invalid ? 2 : 1),
              ),
            ),
          ),
          _Message(vm.message),
        ],
      ),
    );
  }

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Tokens.radiusPill),
    borderSide: BorderSide(color: color, width: width),
  );
}

/// Help text, or the message that replaces it.
class _Message extends StatelessWidget {
  const _Message(this.message);

  final ChatMessage? message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return switch (message) {
      null => Text(
        'Include the country code, e.g. +94 77 123 4567',
        style: TextStyle(color: colors.onSurfaceVariant),
      ),
      ChatMessage.invalid => Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Tokens.space8,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.onSurface,
                  shape: BoxShape.circle,
                ),
                // Fixed size: the badge doesn't grow with the text.
                child: Text(
                  '!',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(color: colors.surface, height: 1),
                ),
              ),
            ),
            const Expanded(
              child: Text('Enter 7 to 15 digits, including the country code'),
            ),
          ],
        ),
      ),
      ChatMessage.openFailed => Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Tokens.space16),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            border: Border.all(color: colors.onSurface),
            borderRadius: BorderRadius.circular(Tokens.radiusTile),
          ),
          child: const Text("Couldn't open WhatsApp. Try again."),
        ),
      ),
    };
  }
}

class _OpenButton extends StatelessWidget {
  const _OpenButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Tokens.space16,
        0,
        Tokens.space16,
        Tokens.space12,
      ),
      child: CustomPaint(
        // Disabled is a dashed outline, not only a colour change.
        foregroundPainter: onPressed == null ? DashedPillPainter(muted) : null,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            textStyle: const TextStyle(fontSize: 16),
            disabledBackgroundColor: Colors.transparent,
            disabledForegroundColor: muted,
          ),
          child: const Text('Open'),
        ),
      ),
    );
  }
}
