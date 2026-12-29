import 'package:amansi_network/amansi_network.dart';

import 'feedback_kind.dart';

class FeedbackRepository {
  FeedbackRepository(this._client);

  final ApiClient _client;

  Future<void> send({required FeedbackKind kind, int? rating, String? message}) async {
    await _client.post(
      '/api/v1/customer/feedback',
      data: {'kind': kind.apiValue, 'topic': 'APP', 'rating': ?rating, 'message': ?message},
    );
  }
}
