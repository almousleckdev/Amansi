import '../../../core/network/api_client.dart';
import 'cart_dto.dart';

class CartRepository {
  CartRepository(this._client);

  final ApiClient _client;
  static const _basePath = '/api/v1/customer/cart';

  Future<CartDto> fetch() async {
    final response = await _client.get(_basePath);
    return CartDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CartDto> addItem({
    required String locationId,
    required String productId,
    required List<String> optionIds,
    required int quantity,
  }) async {
    final response = await _client.post(
      '$_basePath/items',
      data: {
        'locationId': locationId,
        'productId': productId,
        'optionIds': optionIds,
        'quantity': quantity,
      },
    );
    return CartDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CartDto> changeQuantity(String lineId, int quantity) async {
    final response = await _client.put('$_basePath/items/$lineId', data: {'quantity': quantity});
    return CartDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CartDto> removeLine(String lineId) async {
    final response = await _client.delete('$_basePath/items/$lineId');
    return CartDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> clear() async {
    await _client.delete(_basePath);
  }
}
