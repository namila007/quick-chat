import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/services/whatsapp_service.dart';
import 'data/services/widget_number_service.dart';
import 'ui/core/theme.dart';
import 'ui/features/chat/view_models/chat_view_model.dart';
import 'ui/features/chat/views/chat_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final viewModel = ChatViewModel(
    whatsApp: WhatsAppService(),
    widgetNumber: WidgetNumberService(),
  )..init();
  runApp(QuickChatApp(viewModel: viewModel));
}

class QuickChatApp extends StatelessWidget {
  const QuickChatApp({super.key, required this.viewModel});

  final ChatViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quick Chat',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      home: ChatScreen(viewModel: viewModel),
    );
  }
}
