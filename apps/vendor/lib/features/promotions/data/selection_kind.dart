enum SelectionKind {
  menu('MENU'),
  groups('GROUPS'),
  dishes('DISHES');

  const SelectionKind(this.apiName);

  factory SelectionKind.fromApi(String name) => values.firstWhere(
    (kind) => kind.apiName == name,
    orElse: () => throw FormatException('unknown selection kind', name),
  );

  final String apiName;
}
