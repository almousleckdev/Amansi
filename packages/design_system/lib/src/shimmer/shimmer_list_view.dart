import 'package:flutter/material.dart';
import 'shimmer_list_tile.dart';

class ShimmerListView extends StatelessWidget {
  const ShimmerListView({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) => const ShimmerListTile(),
    );
  }
}
