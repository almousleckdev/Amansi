import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'amansi_platform.dart';

class AmansiRefreshableList extends StatelessWidget {
  AmansiRefreshableList({
    super.key,
    required this.onRefresh,
    required List<Widget> children,
    EdgeInsets padding = EdgeInsets.zero,
  }) : controller = null,
       slivers = [
         SliverPadding(
           padding: padding,
           sliver: SliverList(delegate: SliverChildListDelegate(children)),
         ),
       ];

  const AmansiRefreshableList.slivers({super.key, required this.onRefresh, required this.slivers, this.controller});

  final Future<void> Function() onRefresh;
  final List<Widget> slivers;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    if (isCupertinoPlatform(context)) {
      return CustomScrollView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          CupertinoSliverRefreshControl(onRefresh: onRefresh),
          ...slivers,
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(controller: controller, physics: const AlwaysScrollableScrollPhysics(), slivers: slivers),
    );
  }
}
