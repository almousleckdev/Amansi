import 'package:amansi_network/amansi_network.dart';
import 'package:dio/dio.dart';

import '../../restaurant/data/new_location.dart';
import 'business_category.dart';
import 'registration_repository.dart';
import 'restaurant_application.dart';

class ApiRegistrationRepository implements RegistrationRepository {
  const ApiRegistrationRepository(this._client);

  static const _device = 'PHONE';
  static final _root = ApiActor.vendor.apiRoot;

  final ApiClient _client;

  @override
  Future<List<BusinessCategory>> categories() async {
    final response = await _client.get('/api/v1/categories/tree');
    return [
      for (final category in response.data as List<dynamic>)
        BusinessCategory.fromJson(category as Map<String, dynamic>),
    ];
  }

  @override
  Future<TokenPair> register(
    RestaurantApplication application, {
    required String password,
    required String onboardingToken,
  }) async {
    final form = FormData.fromMap({
      'device': _device,
      'password': password,
      'legalName': application.legalName,
      'displayName': application.displayName,
      'businessPhoneNumber': application.phoneNumber,
      'businessEmail': application.email,
      'businessType': application.type.code,
      'primaryCategoryId': application.primaryCategoryId,
      'categoryIds': application.otherCategoryIds,
      'ownerFullName': application.ownerName,
      'ownerIdDocumentType': application.ownerIdType.code,
      for (final MapEntry(key: document, value: path) in application.documents.entries)
        document.field: await MultipartFile.fromFile(path),
    }, ListFormat.multi);
    final response = await _client.post('$_root/registration', data: form, bearerToken: onboardingToken);
    return TokenPair.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> saveAddress(NewLocation location, {required String accessToken}) async {
    final saved = await _client.get('$_root/locations', bearerToken: accessToken);
    if ((saved.data as List<dynamic>).isNotEmpty) return;
    await _client.post('$_root/locations', data: location.toJson(), bearerToken: accessToken);
  }
}
