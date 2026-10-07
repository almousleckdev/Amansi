import 'feedback_kind.dart';
import 'support_category.dart';
import 'support_contacts_dto.dart';

abstract interface class SupportRepository {
  Future<SupportContactsDto> contacts();

  Future<void> sendFeedback({required FeedbackKind kind, int? rating, String? message});

  Future<void> report({required SupportCategory category, required String message, String? deliveryId});
}
