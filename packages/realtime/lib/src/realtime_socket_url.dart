String realtimeSocketUrl(String serverUrl, String endpoint) {
  final base = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
  final secure = base.startsWith('https://');
  final host = base.replaceFirst(RegExp('^https?://'), '');
  return '${secure ? 'wss' : 'ws'}://$host$endpoint';
}
