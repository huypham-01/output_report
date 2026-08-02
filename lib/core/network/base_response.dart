/// Cấu trúc chuẩn cho response dạng danh sách từ API backend.
/// Tương ứng với JSON có trường `data` (List), `meta`, `links`, `success`.
class BaseListResponse<T> {
  final List<T> data;
  final bool success;
  final MetaResponse? meta;

  const BaseListResponse({
    required this.data,
    required this.success,
    this.meta,
  });

  factory BaseListResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonItem,
  ) {
    final rawData = json['data'];
    final List<T> items = rawData is List
        ? rawData
            .whereType<Map<String, dynamic>>()
            .map(fromJsonItem)
            .toList()
        : [];
    return BaseListResponse(
      data: items,
      success: json['success'] as bool? ?? false,
      meta: json['meta'] != null
          ? MetaResponse.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// Metadata phân trang từ API.
class MetaResponse {
  final int currentPage;
  final int? total;
  final int? lastPage;
  final int perPage;

  const MetaResponse({
    required this.currentPage,
    this.total,
    this.lastPage,
    required this.perPage,
  });

  factory MetaResponse.fromJson(Map<String, dynamic> json) {
    return MetaResponse(
      currentPage: json['current_page'] as int? ?? 1,
      total: json['total'] as int?,
      lastPage: json['last_page'] as int?,
      perPage: json['per_page'] as int? ?? 500,
    );
  }
}
