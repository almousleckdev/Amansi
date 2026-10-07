import '../../../core/network/api_client.dart';
import 'pricing_rules_dto.dart';

class PricingRepository {
  PricingRepository(this._client);

  final ApiClient _client;

  Future<PricingRulesDto> rules() async =>
      PricingRulesDto.fromJson((await _client.get('/api/v1/customer/pricing')).data as Map<String, dynamic>);
}
