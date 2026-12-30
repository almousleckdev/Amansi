import 'business_details.dart';
import 'business_image.dart';
import 'business_profile.dart';

abstract interface class BusinessProfileRepository {
  Future<BusinessProfile> fetch();

  Future<BusinessProfile> update(BusinessDetails details);

  Future<BusinessProfile> replaceImage(BusinessImage image, String path);

  Future<BusinessProfile> removeCover();
}
