import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import 'driver_document_dto.dart';
import 'driver_me_dto.dart';
import 'driver_self_profile_dto.dart';
import 'profile_repository.dart';
import 'self_profile_changes.dart';

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._client);

  final ApiClient _client;

  @override
  Future<DriverMeDto> me() async =>
      DriverMeDto.fromJson((await _client.get('/api/v1/driver/me')).data as Map<String, dynamic>);

  @override
  Future<DriverSelfProfileDto> selfProfile() async =>
      DriverSelfProfileDto.fromJson((await _client.get('/api/v1/driver/me/profile')).data as Map<String, dynamic>);

  @override
  Future<void> updateSelfProfile(SelfProfileChanges changes) async {
    await _client.put('/api/v1/driver/me/profile', data: changes.toJson());
  }

  @override
  Future<String> replacePhoto(String filePath) async {
    final form = FormData.fromMap({'photo': await MultipartFile.fromFile(filePath)});
    final response = await _client.post('/api/v1/driver/me/profile/photo', data: form);
    return (response.data as Map<String, dynamic>)['url'] as String;
  }

  @override
  Future<List<DriverDocumentDto>> documents() async {
    final response = await _client.get('/api/v1/driver/me/documents');
    return (response.data as List).map((json) => DriverDocumentDto.fromJson(json as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> renewDocument(String type, String filePath, DateTime expiresOn) async {
    final form = FormData.fromMap({'file': await MultipartFile.fromFile(filePath), 'expiresOn': _isoDate(expiresOn)});
    await _client.post('/api/v1/driver/me/documents/$type', data: form);
  }

  @override
  Future<void> setDocumentExpiry(String type, DateTime expiresOn) async {
    await _client.put('/api/v1/driver/me/documents/$type/expiry', data: {'expiresOn': _isoDate(expiresOn)});
  }

  static String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Future<void> deleteAccount(String password) async {
    await _client.post('/api/v1/driver/account/delete', data: {'password': password});
  }
}
