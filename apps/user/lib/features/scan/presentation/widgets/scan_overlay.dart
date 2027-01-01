import 'dart:math';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'scan_frame.dart';

class ScanOverlay extends StatelessWidget {
  const ScanOverlay({super.key, required this.hasRead, required this.lightIsOn, required this.onLight});

  static const lightKey = Key('scan_light');
  static const _largestFrame = 240.0;
  static const _frameShareOfHeight = 0.36;
  static const _largestLightGap = 48.0;
  static const _lightGapShareOfHeight = 0.05;
  static const _lightSize = 52.0;

  final bool hasRead;
  final bool? lightIsOn;
  final VoidCallback onLight;

  Widget _light(AppLocalizations l10n, bool isOn) => AmansiCircleButton(
    key: lightKey,
    icon: isOn ? AmansiIcons.lightOn : AmansiIcons.lightOff,
    tooltip: isOn ? l10n.scanLightOff : l10n.scanLightOn,
    backgroundColor: isOn ? AmansiColors.accent : const Color(0x73000000),
    iconColor: isOn ? AmansiColors.textPrimary : AmansiColors.surface,
    diameter: _lightSize,
    onPressed: onLight,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final frame = min(_largestFrame, constraints.maxHeight * _frameShareOfHeight);
      final lightGap = min(_largestLightGap, constraints.maxHeight * _lightGapShareOfHeight);
      return Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: ScanFrame(size: frame, color: hasRead ? AmansiColors.success : AmansiColors.surface),
          ),
          if (lightIsOn case final isOn?)
            Positioned(
              top: (constraints.maxHeight + frame) / 2 + lightGap,
              left: 0,
              right: 0,
              child: Center(child: _light(AppLocalizations.of(context), isOn)),
            ),
        ],
      );
    },
  );
}
