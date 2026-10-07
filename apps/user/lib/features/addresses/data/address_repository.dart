import '../../../core/network/api_client.dart';
import 'recipient_gender.dart';
import 'address_dto.dart';

class AddressRepository {
  AddressRepository(this._client);

  final ApiClient _client;
  static const _basePath = '/api/v1/customer/addresses';

  Future<List<AddressDto>> list() async {
    final response = await _client.get(_basePath);
    return (response.data as List)
        .map((json) => AddressDto.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<AddressDto> get(String addressId) async {
    final response = await _client.get('$_basePath/$addressId');
    return AddressDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AddressDto> create({
    required String label,
    required double latitude,
    required double longitude,
    required String landmark,
    String? deliveryNote,
    required String recipientName,
    required String recipientPhone,
    RecipientGender? recipientGender,
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) async {
    final response = await _client.post(
      _basePath,
      data: _body(
        label: label,
        latitude: latitude,
        longitude: longitude,
        landmark: landmark,
        deliveryNote: deliveryNote,
        recipientName: recipientName,
        recipientPhone: recipientPhone,
        recipientGender: recipientGender,
        street: street,
        neighborhood: neighborhood,
        city: city,
        buildingDetails: buildingDetails,
      ),
    );
    return AddressDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AddressDto> update({
    required String addressId,
    required String label,
    required double latitude,
    required double longitude,
    required String landmark,
    String? deliveryNote,
    required String recipientName,
    required String recipientPhone,
    RecipientGender? recipientGender,
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) async {
    final response = await _client.put(
      '$_basePath/$addressId',
      data: _body(
        label: label,
        latitude: latitude,
        longitude: longitude,
        landmark: landmark,
        deliveryNote: deliveryNote,
        recipientName: recipientName,
        recipientPhone: recipientPhone,
        recipientGender: recipientGender,
        street: street,
        neighborhood: neighborhood,
        city: city,
        buildingDetails: buildingDetails,
      ),
    );
    return AddressDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AddressDto> makeDefault(String addressId) async {
    final response = await _client.post('$_basePath/$addressId/default');
    return AddressDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String addressId) async {
    await _client.delete('$_basePath/$addressId');
  }

  Map<String, dynamic> _body({
    required String label,
    required double latitude,
    required double longitude,
    required String landmark,
    String? deliveryNote,
    required String recipientName,
    required String recipientPhone,
    RecipientGender? recipientGender,
    String? street,
    String? neighborhood,
    String? city,
    String? buildingDetails,
  }) {
    return {
      'label': label,
      'latitude': latitude,
      'longitude': longitude,
      'landmark': landmark,
      'deliveryNote': ?deliveryNote,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'recipientGender': ?recipientGender?.apiValue,
      'street': ?street,
      'neighborhood': ?neighborhood,
      'city': ?city,
      'buildingDetails': ?buildingDetails,
    };
  }
}
