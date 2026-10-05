import 'package:rider_app/features/support/data/support_category.dart';
import 'package:rider_app/features/support/data/support_contacts_dto.dart';
import 'package:rider_app/features/support/data/support_repository.dart';

class FakeSupportRepository implements SupportRepository {
  SupportContactsDto contactsState = const SupportContactsDto(
    supportPhone: '+22370000100',
    emergencyPhone: '+22370000911',
  );
  final List<String> reports = [];

  @override
  Future<SupportContactsDto> contacts() async => contactsState;

  @override
  Future<void> report({required SupportCategory category, required String message, String? deliveryId}) async {
    reports.add('${category.apiValue}:$message:${deliveryId ?? ''}');
  }
}
