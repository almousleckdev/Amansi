import 'package:user_app/features/feedback/data/feedback_kind.dart';
import 'package:user_app/features/feedback/data/feedback_repository.dart';

class FakeFeedbackRepository implements FeedbackRepository {
  final List<String> sent = [];
  Exception? error;

  @override
  Future<void> send({required FeedbackKind kind, int? rating, String? message}) async {
    if (error != null) throw error!;
    sent.add('${kind.apiValue}:${rating ?? ''}:${message ?? ''}');
  }
}
