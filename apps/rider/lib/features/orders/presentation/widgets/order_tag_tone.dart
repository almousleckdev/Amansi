import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/painting.dart';

enum OrderTagTone {
  success(AmansiColors.success),
  danger(AmansiColors.danger);

  const OrderTagTone(this.color);

  final Color color;
}
