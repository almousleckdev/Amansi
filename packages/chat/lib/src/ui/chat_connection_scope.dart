import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../realtime/chat_socket.dart';
import '../state/chat_socket_provider.dart';

class ChatConnectionScope extends ConsumerStatefulWidget {
  const ChatConnectionScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ChatConnectionScope> createState() => _ChatConnectionScopeState();
}

class _ChatConnectionScopeState extends ConsumerState<ChatConnectionScope> with WidgetsBindingObserver {
  late final ChatSocket _socket;

  @override
  void initState() {
    super.initState();
    _socket = ref.read(chatSocketProvider);
    WidgetsBinding.instance.addObserver(this);
    unawaited(_socket.start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(_socket.start());
      case AppLifecycleState.paused || AppLifecycleState.detached:
        unawaited(_socket.stop());
      case AppLifecycleState.inactive || AppLifecycleState.hidden:
        return;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_socket.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
