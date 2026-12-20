import 'dart:async';
import 'dart:convert';

import 'package:amansi_realtime/amansi_realtime.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../data/chat_api.dart';
import '../models/chat_api_exception.dart';
import '../models/chat_event.dart';
import '../models/chat_role.dart';
import 'chat_socket.dart';

class StompChatSocket implements ChatSocket {
  StompChatSocket({
    required this.api,
    required this.serverUrl,
    required this.selfRole,
    this.backoff = const RealtimeBackoff(),
  });

  static const _heartbeat = Duration(seconds: 10);
  static const _connectionTimeout = Duration(seconds: 15);

  final ChatApi api;
  final String serverUrl;
  final ChatRole selfRole;
  final RealtimeBackoff backoff;

  final _events = StreamController<ChatEvent>.broadcast();
  final _connection = StreamController<bool>.broadcast();
  StompClient? _client;
  Timer? _retry;
  bool _wanted = false;
  bool _connecting = false;
  bool _connected = false;
  int _attempt = 0;

  @override
  Stream<ChatEvent> get events => _events.stream;

  @override
  Stream<bool> get connection => _connection.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> start() async {
    _wanted = true;
    if (_client != null || _connecting) return;
    await _connect();
  }

  @override
  Future<void> stop() async {
    _wanted = false;
    _retry?.cancel();
    _release(_client);
    _client = null;
    _connecting = false;
    _setConnected(false);
  }

  @override
  void typing(String conversationId) {
    if (_connected) {
      _client?.send(destination: '/app/chat/conversations/$conversationId/typing', body: '');
    }
  }

  Future<void> _connect() async {
    _connecting = true;
    try {
      final ticket = await api.ticket();
      if (!_wanted) {
        _connecting = false;
        return;
      }
      late final StompClient client;
      client = StompClient(
        config: StompConfig(
          url: realtimeSocketUrl(serverUrl, ticket.endpoint),
          stompConnectHeaders: {'ticket': ticket.ticket},
          reconnectDelay: Duration.zero,
          heartbeatIncoming: _heartbeat,
          heartbeatOutgoing: _heartbeat,
          connectionTimeout: _connectionTimeout,
          onConnect: (_) {
            _attempt = 0;
            _connecting = false;
            client.subscribe(destination: ticket.partyTopic, callback: _onFrame);
            _setConnected(true);
          },
          onStompError: (_) => _lost(client),
          onWebSocketError: (_) => _lost(client),
          onWebSocketDone: () => _lost(client),
          onDisconnect: (_) => _lost(client),
        ),
      );
      _client = client;
      client.activate();
    } on ChatApiException catch (failure) {
      _connecting = false;
      if (failure.isUnauthorized) {
        _wanted = false;
        return;
      }
      _scheduleRetry();
    }
  }

  void _lost(StompClient client) {
    if (!identical(_client, client)) return;
    _release(client);
    _client = null;
    _connecting = false;
    _setConnected(false);
    if (_wanted) _scheduleRetry();
  }

  void _release(StompClient? client) {
    try {
      client?.deactivate();
    } on StompBadStateException {
      return;
    }
  }

  void _scheduleRetry() {
    _retry?.cancel();
    _retry = Timer(backoff.delay(_attempt++), () {
      if (_wanted && _client == null && !_connecting) _connect();
    });
  }

  void _setConnected(bool connected) {
    if (_connected == connected) return;
    _connected = connected;
    _connection.add(connected);
  }

  void _onFrame(StompFrame frame) {
    final body = frame.body;
    if (body == null) return;
    try {
      final event = ChatEvent.fromJson(jsonDecode(body) as Map<String, dynamic>, selfRole);
      if (event != null) _events.add(event);
    } on FormatException {
      return;
    }
  }
}
