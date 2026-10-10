class InvitationTokenParser {
  const InvitationTokenParser._();

  static final RegExp _token = RegExp(r'^[A-Za-z0-9_-]{40,120}$');

  static String? parse(String? scanned) {
    final raw = scanned?.trim();
    if (raw == null || raw.isEmpty || raw.length > 600) return null;
    if (_token.hasMatch(raw)) return raw;
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme) return null;
    final fromQuery = uri.queryParameters['token'];
    if (fromQuery != null && _token.hasMatch(fromQuery)) return fromQuery;
    final segments = uri.pathSegments.where((segment) => segment.isNotEmpty).toList();
    if (segments.isEmpty) return null;
    final last = segments.last;
    return _token.hasMatch(last) ? last : null;
  }
}
