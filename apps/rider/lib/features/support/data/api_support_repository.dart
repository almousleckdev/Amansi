import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_network/amansi_network.dart';

import 'support_category.dart';
import 'support_contacts_dto.dart';
import 'support_repository.dart';

class ApiSupportRepository implements SupportRepository {
  ApiSupportRepository(this._client);

  static const _base = '/api/v1/driver/support';

  final ApiClient _client;

  @override
  Future<SupportContactsDto> contacts() async =>
      SupportContactsDto.fromJson((await _client.get('$_base/contacts')).data as Map<String, dynamic>);

  @override
  Future<void> sendFeedback({required FeedbackKind kind, int? rating, String? message}) async {
    await _client.post(
      '/api/v1/driver/feedback',
      data: {'kind': kind.apiValue, 'topic': 'APP', 'rating': ?rating, 'message': ?message},
    );
  }

  @override
  Future<void> report({required SupportCategory category, required String message, String? deliveryId}) async {
    await _client.post(
      '$_base/requests',
      data: {'category': category.apiValue, 'message': message, 'deliveryId': ?deliveryId},
    );
  }
}
