import 'package:amansi_network/amansi_network.dart';

import 'attach_result_dto.dart';
import 'invitation_dto.dart';
import 'invitation_overview_dto.dart';
import 'referral_reward_dto.dart';
import 'referrals_page_dto.dart';
import 'referred_by_dto.dart';

class ReferralRepository {
  ReferralRepository(this._client);

  static const pageSize = 20;
  static const _basePath = '/api/v1/customer/referrals';

  final ApiClient _client;

  Future<InvitationOverviewDto> overview() async {
    final response = await _client.get('$_basePath/invitation');
    return InvitationOverviewDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<InvitationDto> createInvitation() async {
    final response = await _client.post('$_basePath/invitation');
    return InvitationDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AttachResultDto> attach(String token) async {
    final response = await _client.post('$_basePath/attach', data: {'token': token});
    return AttachResultDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<ReferralsPageDto> history({required int page}) async {
    final response = await _client.get(_basePath, queryParameters: {'page': page, 'size': pageSize});
    return ReferralsPageDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<ReferralRewardDto>> rewards() async {
    final response = await _client.get('$_basePath/rewards');
    return [for (final reward in response.data as List) ReferralRewardDto.fromJson(reward as Map<String, dynamic>)];
  }

  Future<ReferredByDto?> referredBy() async {
    final response = await _client.get('$_basePath/me');
    final data = response.data;
    if (response.statusCode == 204 || data == null || data == '') return null;
    return ReferredByDto.fromJson(data as Map<String, dynamic>);
  }
}
