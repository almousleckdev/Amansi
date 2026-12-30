import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/rider_vehicle.dart';

class ApplicationVehiclePicker extends StatelessWidget {
  const ApplicationVehiclePicker({super.key, required this.selected, required this.onSelected, this.error});

  final RiderVehicle? selected;
  final ValueChanged<RiderVehicle> onSelected;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final choices = {
      RiderVehicle.motorcycle: (AmansiIcons.rider, l10n.vehicleMotorcycle),
      RiderVehicle.bicycle: (AmansiIcons.bicycle, l10n.vehicleBicycle),
      RiderVehicle.car: (AmansiIcons.car, l10n.vehicleCar),
    };
    final message = error;
    return ApplicationProblemSpot(
      present: message != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final MapEntry(key: vehicle, value: (icon, label)) in choices.entries) ...[
                if (vehicle != choices.keys.first) const SizedBox(width: AmansiSpacing.s),
                Expanded(child: _tile(vehicle, icon, label)),
              ],
            ],
          ),
          if (message != null) ApplicationProblemText(message: message),
        ],
      ),
    );
  }

  Widget _tile(RiderVehicle vehicle, AmansiIconData icon, String label) {
    final active = vehicle == selected;
    final color = active ? AmansiColors.surface : AmansiColors.textPrimary;
    return Semantics(
      button: true,
      selected: active,
      child: AmansiTappable(
        onTap: () => onSelected(vehicle),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s + 2),
          decoration: BoxDecoration(
            color: active ? AmansiColors.primary : AmansiColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              AmansiIcon(icon, color: color),
              const SizedBox(height: AmansiSpacing.xs),
              Text(
                label,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
