import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class HomeShelf extends StatelessWidget {
  const HomeShelf({super.key, required this.title, required this.children, this.action});

  final String title;
  final List<Widget> children;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s),
        child: Row(
          children: [
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            ?action,
          ],
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: AmansiSpacing.s + 2, children: children),
      ),
    ],
  );
}
