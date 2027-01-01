class TableLink {
  const TableLink._();

  static final _code = RegExp(r'^[A-Za-z0-9]{1,64}$');

  static String? codeIn(String? link) {
    final segments = Uri.tryParse(link?.trim() ?? '')?.pathSegments ?? const [];
    if (segments.length < 2 || segments[segments.length - 2] != 't') return null;
    return _code.hasMatch(segments.last) ? segments.last : null;
  }
}
