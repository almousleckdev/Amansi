class ApiPage<T> {
  const ApiPage({required this.items, required this.page, required this.size, required this.total});

  factory ApiPage.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic> item) itemOf) => ApiPage(
    items: [for (final item in json['items'] as List<dynamic>) itemOf(item as Map<String, dynamic>)],
    page: (json['page'] as num).toInt(),
    size: (json['size'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );

  final List<T> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
