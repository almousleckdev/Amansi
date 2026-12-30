import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/restaurant/data/business_details.dart';
import 'package:vendor_app/features/restaurant/data/business_image.dart';
import 'package:vendor_app/features/restaurant/data/business_profile.dart';
import 'package:vendor_app/features/restaurant/data/business_profile_repository.dart';

class FakeBusinessProfileRepository implements BusinessProfileRepository {
  BusinessProfile profile = const BusinessProfile(
    legalName: 'Awa SARL',
    details: BusinessDetails(
      displayName: 'Chez Awa',
      description: 'Cuisine malienne',
      phoneNumber: '+22370000001',
      email: 'awa@example.com',
    ),
  );
  ApiException? failure;
  final List<String> changes = [];

  BusinessProfile _change(String entry, {BusinessDetails? details, String? logoUrl, String? coverUrl}) {
    if (failure case final failure?) throw failure;
    changes.add(entry);
    return profile = BusinessProfile(
      legalName: profile.legalName,
      details: details ?? profile.details,
      logoUrl: logoUrl ?? profile.logoUrl,
      coverUrl: coverUrl,
    );
  }

  @override
  Future<BusinessProfile> fetch() async {
    if (failure case final failure?) throw failure;
    return profile;
  }

  @override
  Future<BusinessProfile> update(BusinessDetails details) async =>
      _change('update', details: details, coverUrl: profile.coverUrl);

  @override
  Future<BusinessProfile> replaceImage(BusinessImage image, String path) async {
    final url = 'https://photos.example/${image.name}.jpg';
    return image == BusinessImage.logo
        ? _change('logo', logoUrl: url, coverUrl: profile.coverUrl)
        : _change('cover', coverUrl: url);
  }

  @override
  Future<BusinessProfile> removeCover() async => _change('removeCover');
}
