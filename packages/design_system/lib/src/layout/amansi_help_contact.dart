import 'package:flutter/foundation.dart';

import '../icons/amansi_icon_data.dart';

class AmansiHelpContact {
  const AmansiHelpContact({required this.icon, required this.label, required this.detail, required this.onPressed});

  final AmansiIconData icon;
  final String label;
  final String detail;
  final VoidCallback onPressed;
}
