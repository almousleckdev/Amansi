DateTime? readOptionalTime(Object? value) => value == null ? null : DateTime.parse(value as String);
