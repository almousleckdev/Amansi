import '../../../core/network/api_client.dart';
import 'category_dto.dart';

class CategoryRepository {
  CategoryRepository(this._client);

  final ApiClient _client;

  Future<List<CategoryDto>> listCuisineCategories() async {
    final response = await _client.get(
      '/api/v1/categories',
      queryParameters: {'kind': 'CUISINE'},
    );
    return (response.data as List)
        .map((json) => CategoryDto.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
