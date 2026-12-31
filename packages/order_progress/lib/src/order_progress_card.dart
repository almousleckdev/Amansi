import 'progress_subject.dart';
import 'progress_target.dart';

class OrderProgressCard {
  const OrderProgressCard({
    required this.target,
    required this.stage,
    required this.percent,
    required this.headline,
    required this.updatedAt,
    this.detail,
    this.countdownTo,
    this.shownUntil,
    this.sounds = false,
  });

  factory OrderProgressCard.fromJson(ProgressSubject subject, Map<String, dynamic> json) => OrderProgressCard(
    target: (subject: subject, id: json[subject.idName] as String),
    stage: json['stage'] as String,
    percent: json['percent'] as int,
    headline: json['headline'] as String,
    detail: json['detail'] as String?,
    countdownTo: json['countdownTo'] as int?,
    shownUntil: json['shownUntil'] as int?,
    updatedAt: json['updatedAt'] as int,
  );

  static OrderProgressCard? ofPush(Map<String, dynamic> data) {
    final subject = ProgressSubject.ofPushType(data['type']);
    if (subject == null) return null;
    final id = data[subject.idName];
    final stage = data['stage'];
    final headline = data['headline'];
    final percent = _number(data['percent']);
    final updatedAt = _number(data['updatedAt']);
    if (id is! String || stage is! String || headline is! String || percent == null || updatedAt == null) {
      return null;
    }
    return OrderProgressCard(
      target: (subject: subject, id: id),
      stage: stage,
      percent: percent,
      headline: headline,
      detail: data['detail'] as String?,
      countdownTo: _number(data['countdownTo']),
      shownUntil: _number(data['shownUntil']),
      updatedAt: updatedAt,
      sounds: data['sound'] == 'true',
    );
  }

  final ProgressTarget target;
  final String stage;
  final int percent;
  final String headline;
  final String? detail;
  final int? countdownTo;
  final int? shownUntil;
  final int updatedAt;
  final bool sounds;

  Map<String, Object?> toMap() => {
    'subject': target.subject.wireName,
    'id': target.id,
    'stage': stage,
    'percent': percent,
    'headline': headline,
    'detail': detail,
    'countdownTo': countdownTo,
    'shownUntil': shownUntil,
    'updatedAt': updatedAt,
    'sounds': sounds,
  };

  static int? _number(Object? value) => int.tryParse('$value');
}
