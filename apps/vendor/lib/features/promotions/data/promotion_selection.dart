import 'selection_kind.dart';

class PromotionSelection {
  const PromotionSelection(this.kind, this.itemIds);

  const PromotionSelection.wholeMenu() : this(SelectionKind.menu, const []);

  factory PromotionSelection.fromJson(Map<String, dynamic> json) => PromotionSelection(
    SelectionKind.fromApi(json['selection'] as String),
    (json['itemIds'] as List<dynamic>).cast<String>(),
  );

  final SelectionKind kind;
  final List<String> itemIds;

  bool get isWholeMenu => kind == SelectionKind.menu;

  static const _smallestSetMenu = 2;

  bool get canBeASetMenu => kind == SelectionKind.dishes && itemIds.length >= _smallestSetMenu;

  bool get isEmpty => !isWholeMenu && itemIds.isEmpty;

  Map<String, dynamic> toJson() => {'selection': kind.apiName, 'itemIds': itemIds};
}
