import 'package:amansi_network/amansi_network.dart';
import 'package:dio/dio.dart';

import 'business_details.dart';
import 'business_image.dart';
import 'business_profile.dart';
import 'business_profile_repository.dart';

class ApiBusinessProfileRepository implements BusinessProfileRepository {
  const ApiBusinessProfileRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/business';

  final ApiClient _client;

  @override
  Future<BusinessProfile> fetch() async => _read(await _client.get(_root));

  @override
  Future<BusinessProfile> update(BusinessDetails details) async =>
      _read(await _client.put(_root, data: details.toJson()));

  @override
  Future<BusinessProfile> replaceImage(BusinessImage image, String path) async {
    final form = FormData.fromMap({image.field: await MultipartFile.fromFile(path)});
    return _read(await _client.post('$_root/${image.path}', data: form));
  }

  @override
  Future<BusinessProfile> removeCover() async => _read(await _client.delete('$_root/${BusinessImage.cover.path}'));

  BusinessProfile _read(Response<dynamic> response) => BusinessProfile.fromJson(response.data as Map<String, dynamic>);
}
