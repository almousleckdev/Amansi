import 'package:amansi_network/amansi_network.dart';
import 'package:dio/dio.dart';
import 'customer_profile_dto.dart';

class CustomerProfileRepository {
  CustomerProfileRepository(this._client);

  final ApiClient _client;
  static const _basePath = '/api/v1/customer/account';

  Future<CustomerProfileDto> getProfile() async {
    final response = await _client.get('$_basePath/profile');
    return CustomerProfileDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CustomerProfileDto> updateProfile({String? name, String? email}) async {
    final response = await _client.put('$_basePath/profile', data: {'name': ?name, 'email': ?email});
    return CustomerProfileDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CustomerProfileDto> replaceAvatar(String filePath) async {
    final formData = FormData.fromMap({'avatar': await MultipartFile.fromFile(filePath)});
    final response = await _client.post('$_basePath/avatar', data: formData);
    return CustomerProfileDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteAccount({String? password}) async {
    await _client.post('$_basePath/delete', data: {'password': password});
  }
}
