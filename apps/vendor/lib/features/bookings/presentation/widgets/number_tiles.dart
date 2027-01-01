import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'dining_table_tile.dart';
import 'dining_table_tiles.dart';

class NumberTiles extends StatelessWidget {
  const NumberTiles({super.key, required this.numbers});

  final List<int> numbers;

  @override
  Widget build(BuildContext context) => DiningTableTiles(
    children: [
      for (final number in numbers)
        DiningTableTile(
          label: '$number',
          filled: true,
          onTap: null,
          child: Text(
            '$number',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.primary),
          ),
        ),
    ],
  );
}
