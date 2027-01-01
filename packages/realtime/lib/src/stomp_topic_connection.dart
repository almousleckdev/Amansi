import 'dart:async';

import 'package:stomp_dart_client/stomp_dart_client.dart';

import 'realtime_backoff.dart';
import 'realtime_socket_url.dart';
import 'realtime_ticket_exception.dart';
import 'realtime_ticket_source.dart';
import 'topic_connection.dart';

class StompTopicConnection implements TopicConnection {
  StompTopicConnection({
    required this.tickets,
    required this.serverUrl,
    this.topic,
    this.backoff = const RealtimeBackoff(),
  });

  static const _heartbeat = Duration(seconds: 10);
  static const _connectionTimeout = Duration(seconds: 15);

  final RealtimeTicketSource tickets;
  final String serverUrl;
  final String? topic;
  final RealtimeBackoff backoff;

  final _frames = StreamController<String>.broadcast();
  final _connection = StreamController<bool>.broadcast();
  StompClient? _client;
  Timer? _retry;
  bool _wanted = false;
  bool _connecting = false;
  bool _connected = false;
  int _attempt = 0;

  @override
  Stream<String> get frames => _frames.stream;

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
  void send(String destination) {
    if (_connected) _client?.send(destination: destination, body: '');
  }

  Future<void> _connect() async {
    _connecting = true;
    try {
      final ticket = await tickets.ticket();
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
            client.subscribe(destination: topic ?? ticket.partyTopic!, callback: _onFrame);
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
    } on RealtimeTicketException catch (failure) {
      _connecting = false;
      if (failure.unauthorized) {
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
    if (body != null) _frames.add(body);
  }
}
