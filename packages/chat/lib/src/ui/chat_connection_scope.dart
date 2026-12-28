import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../realtime/chat_socket.dart';
import '../models/chat_event.dart';
import '../models/chat_event_type.dart';
import '../state/chat_incoming_message_provider.dart';
import '../state/chat_socket_provider.dart';
import '../state/conversation_controller.dart';

class ChatConnectionScope extends ConsumerStatefulWidget {
  const ChatConnectionScope({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  ConsumerState<ChatConnectionScope> createState() => _ChatConnectionScopeState();
}

class _ChatConnectionScopeState extends ConsumerState<ChatConnectionScope> with WidgetsBindingObserver {
  late final ChatSocket _socket;
  StreamSubscription<ChatEvent>? _incoming;

  @override
  void initState() {
    super.initState();
    _socket = ref.read(chatSocketProvider);
    WidgetsBinding.instance.addObserver(this);
    _incoming = _socket.events
        .where((event) => event.type == ChatEventType.message && (event.message?.needsAttention ?? false))
        .listen(_onIncoming);
    if (widget.enabled) unawaited(_socket.start());
  }

  void _onIncoming(ChatEvent event) {
    final conversationId = event.conversationId;
    if (!widget.enabled || conversationId == null) return;
    if (ref.exists(conversationProvider(conversationId))) return;
    ref.read(chatIncomingMessageHandlerProvider)(conversationId);
  }

  @override
  void didUpdateWidget(ChatConnectionScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled == widget.enabled) return;
    unawaited(widget.enabled ? _socket.start() : _socket.stop());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (widget.enabled) unawaited(_socket.start());
      case AppLifecycleState.paused || AppLifecycleState.detached:
        unawaited(_socket.stop());
      case AppLifecycleState.inactive || AppLifecycleState.hidden:
        return;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_incoming?.cancel());
    unawaited(_socket.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
