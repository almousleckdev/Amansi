import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'amansi_icon_data.dart';

class AmansiIcon extends StatelessWidget {
  const AmansiIcon(this.data, {super.key, this.size, this.color});

  final AmansiIconData data;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Icon(data.resolve(context), size: size, color: color);
}
