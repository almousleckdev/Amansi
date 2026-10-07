List<T> readObjectList<T>(Object? json, T Function(Map<String, dynamic>) parse) =>
    (json as List).map((item) => parse(item as Map<String, dynamic>)).toList();
