import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/driver_profile_dto.dart';
import 'rider_application_notifier.dart';
import 'rider_application_state.dart';

final applicationProfileProvider = FutureProvider.autoDispose.family<DriverProfileDto, String>((ref, token) {
  return ref.read(driverAuthRepositoryProvider).fetchProfile(token);
});

final riderApplicationProvider = NotifierProvider.autoDispose
    .family<RiderApplicationNotifier, RiderApplicationState, String>(RiderApplicationNotifier.new);
