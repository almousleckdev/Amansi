import 'package:flutter/widgets.dart';

import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';

enum AmansiMessageTone {
  success(AmansiColors.messageSuccess, AmansiIcons.done),
  error(AmansiColors.messageError, AmansiIcons.error),
  warning(AmansiColors.messageWarning, AmansiIcons.warning),
  info(AmansiColors.primary, AmansiIcons.info);

  const AmansiMessageTone(this.color, this.icon);

  final Color color;
  final AmansiIconData icon;
}
