// P05 – Sayfalı liste cevabı
class PageResult<T> {
  const PageResult({
    required this.content,
    required this.page,
    required this.totalPages,
  });

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromItem,
  ) => PageResult(
    content: [
      for (final item in json['content'] as List)
        fromItem(item as Map<String, dynamic>),
    ],
    page: json['page'] as int,
    totalPages: json['totalPages'] as int,
  );

  final List<T> content;
  final int page;
  final int totalPages;

  bool get hasMore => page + 1 < totalPages;
}
