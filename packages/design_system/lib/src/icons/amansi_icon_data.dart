import 'package:flutter/widgets.dart';

class AmansiIconData {
  const AmansiIconData(this.icon);

  final IconData icon;

  IconData resolve(BuildContext context) => icon;
}
