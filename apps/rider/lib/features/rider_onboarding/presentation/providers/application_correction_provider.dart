import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/driver_profile_dto.dart';
import 'application_correction_notifier.dart';
import 'application_correction_state.dart';

final applicationProfileProvider = FutureProvider.autoDispose.family<DriverProfileDto, String>((ref, token) {
  return ref.read(driverAuthRepositoryProvider).fetchProfile(token);
});

final applicationCorrectionProvider =
    NotifierProvider.autoDispose.family<ApplicationCorrectionNotifier, ApplicationCorrectionState, String>(
  ApplicationCorrectionNotifier.new,
);
