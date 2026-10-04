import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiPagedGrid extends StatefulWidget {
  const AmansiPagedGrid({super.key, required this.children, this.columns = 5, this.rows = 2, this.itemHeight = 100});

  static const dotsKey = Key('amansi_paged_grid_dots');

  final List<Widget> children;
  final int columns;
  final int rows;
  final double itemHeight;

  @override
  State<AmansiPagedGrid> createState() => _AmansiPagedGridState();
}

class _AmansiPagedGridState extends State<AmansiPagedGrid> {
  int _page = 0;

  int get _perPage => widget.columns * widget.rows;

  int get _pageCount => (widget.children.length / _perPage).ceil();

  List<Widget> _cellsOf(int page) {
    final start = page * _perPage;
    final end = (start + _perPage).clamp(0, widget.children.length);
    return widget.children.sublist(start, end);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.children.isEmpty) return const SizedBox.shrink();
    final rowsOnFirstPage = (_cellsOf(0).length / widget.columns).ceil();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: rowsOnFirstPage * widget.itemHeight,
          child: PageView.builder(
            itemCount: _pageCount,
            onPageChanged: (page) => setState(() => _page = page),
            itemBuilder: (_, page) {
              final cells = _cellsOf(page);
              final rowsOnPage = (cells.length / widget.columns).ceil();
              return Column(
                children: [
                  for (var row = 0; row < rowsOnPage; row++)
                    SizedBox(
                      height: widget.itemHeight,
                      child: Row(
                        children: [
                          for (var column = 0; column < widget.columns; column++)
                            Expanded(
                              child: row * widget.columns + column < cells.length
                                  ? cells[row * widget.columns + column]
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (_pageCount > 1) ...[
          const SizedBox(height: AmansiSpacing.s),
          Row(
            key: AmansiPagedGrid.dotsKey,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var page = 0; page < _pageCount; page++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: page == _page ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: page == _page ? AmansiColors.primary : AmansiColors.shimmerBase,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
