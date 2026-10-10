import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/invitation_overview_dto.dart';

class InvitationOverviewController extends AutoDisposeAsyncNotifier<InvitationOverviewDto> {
  @override
  Future<InvitationOverviewDto> build() => ref.read(referralRepositoryProvider).overview();

  Future<void> create() async {
    await ref.read(referralRepositoryProvider).createInvitation();
    state = await AsyncValue.guard(() => ref.read(referralRepositoryProvider).overview());
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(() => ref.read(referralRepositoryProvider).overview());
  }
}

final invitationOverviewProvider =
    AsyncNotifierProvider.autoDispose<InvitationOverviewController, InvitationOverviewDto>(
      InvitationOverviewController.new,
    );
