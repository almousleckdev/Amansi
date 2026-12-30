import '../../restaurant/data/new_location.dart';
import 'business_type.dart';
import 'owner_id_type.dart';
import 'registration_document.dart';

class RestaurantApplication {
  const RestaurantApplication({
    required this.legalName,
    required this.displayName,
    required this.phoneNumber,
    required this.email,
    required this.type,
    required this.primaryCategoryId,
    required this.otherCategoryIds,
    required this.ownerName,
    required this.ownerIdType,
    required this.documents,
    required this.location,
  });

  final String legalName;
  final String displayName;
  final String phoneNumber;
  final String email;
  final BusinessType type;
  final String primaryCategoryId;
  final List<String> otherCategoryIds;
  final String ownerName;
  final OwnerIdType ownerIdType;
  final Map<RegistrationDocument, String> documents;
  final NewLocation location;
}
