const _liveApiBaseUrl = 'https://api.naddinaexpress.com';
const _localApiBaseUrl = 'http://localhost:8080';

String resolveApiBaseUrl({required String configured, required bool isRelease}) {
  if (configured.isNotEmpty) return configured;
  return isRelease ? _liveApiBaseUrl : _localApiBaseUrl;
}
