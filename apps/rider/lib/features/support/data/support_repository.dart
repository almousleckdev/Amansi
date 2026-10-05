import 'support_category.dart';
import 'support_contacts_dto.dart';

abstract interface class SupportRepository {
  Future<SupportContactsDto> contacts();

  Future<void> report({required SupportCategory category, required String message, String? deliveryId});
}
