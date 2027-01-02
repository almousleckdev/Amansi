import 'table_call_reason.dart';

class TableCall {
  const TableCall({required this.id, required this.reason, this.answeredAt, this.nextCallAt});

  static TableCall? maybeFromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    DateTime? time(String field) => switch (json[field]) {
      final String value => DateTime.parse(value),
      _ => null,
    };
    return TableCall(
      id: json['id'] as String,
      reason: TableCallReason.parse(json['reason'] as String),
      answeredAt: time('answeredAt'),
      nextCallAt: time('nextCallAt'),
    );
  }

  final String id;
  final TableCallReason reason;
  final DateTime? answeredAt;
  final DateTime? nextCallAt;

  bool get isOpen => answeredAt == null;

  bool blocksAnotherAt(DateTime now) => isOpen || (nextCallAt?.isAfter(now) ?? false);
}
