import 'package:rider_app/features/rider_onboarding/presentation/providers/rider_onboarding_notifier.dart';
import 'package:rider_app/features/rider_onboarding/presentation/providers/rider_onboarding_state.dart';

class PresetOnboardingNotifier extends RiderOnboardingNotifier {
  PresetOnboardingNotifier(this._initial);

  final RiderOnboardingState _initial;

  @override
  RiderOnboardingState build() => _initial;
}
