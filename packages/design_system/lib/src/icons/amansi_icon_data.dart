import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../adaptive/amansi_platform.dart';

class AmansiIconData {
  const AmansiIconData({required this.material, required this.cupertino});

  final IconData material;
  final IconData cupertino;

  IconData resolve(BuildContext context) => isCupertinoPlatform(context) ? cupertino : material;
}
