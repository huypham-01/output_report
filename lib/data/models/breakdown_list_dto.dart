/// DTO cho danh sách máy đang chờ / đã sửa chữa từ BreakdownController
class BreakdownListItem {
  final String? uuid;
  final String? machineId;
  final String? equipmentUuid;
  final String? shift;
  final String? status; // "on_wait" (chờ sửa) | "fixed" (đã sửa) | giá trị khác
  final String? description;
  final String? createdAt;
  final String? updatedAt;

  // Thông tin lỗi (Issue)
  final String? issueCode;
  final String? issueVi;
  final String? issueCn;
  final String? issueLabel;
  final String? issueCodes;

  // Phân loại thiết bị
  final String? family;
  final String? category;

  // Người báo cáo
  final String? reportedByName;
  final String? reportedByEmployeeId;
  final String? reporterId;

  // Thông tin bảo trì / sửa chữa
  final String? maintenanceUuid;
  final String? note;
  final String? fixedAt;
  final String? methodCode;
  final String? methodVi;
  final String? methodCn;
  final String? methodLabel;
  final String? methodCodes;
  final String? fixedByName;
  final String? fixedByEmployeeId;
  final String? fixerId;

  const BreakdownListItem({
    this.uuid,
    this.machineId,
    this.equipmentUuid,
    this.shift,
    this.status,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.issueCode,
    this.issueVi,
    this.issueCn,
    this.issueLabel,
    this.issueCodes,
    this.family,
    this.category,
    this.reportedByName,
    this.reportedByEmployeeId,
    this.reporterId,
    this.maintenanceUuid,
    this.note,
    this.fixedAt,
    this.methodCode,
    this.methodVi,
    this.methodCn,
    this.methodLabel,
    this.methodCodes,
    this.fixedByName,
    this.fixedByEmployeeId,
    this.fixerId,
  });

  /// Kiểm tra trạng thái đã sửa xong
  bool get isRepaired {
    final s = status?.toLowerCase().trim();
    return s == 'fixed' ||
        s == 'repaired' ||
        s == 'closed' ||
        s == 'completed' ||
        s == 'done';
  }

  /// Kiểm tra trạng thái đang chờ sửa
  bool get isPending => !isRepaired;

  /// Tên / mã máy hiển thị chính
  String get displayMachineName => (machineId != null && machineId!.isNotEmpty)
      ? machineId!
      : (equipmentUuid ?? 'Không rõ máy');

  /// Nhãn hiển thị sự cố
  String get displayIssue {
    if (issueLabel != null && issueLabel!.isNotEmpty) return issueLabel!;
    if (issueVi != null && issueVi!.isNotEmpty) return issueVi!;
    if (description != null && description!.isNotEmpty) return description!;
    return 'Chưa ghi nhận lỗi cụ thể';
  }

  /// Phương pháp xử lý
  String? get displayMethod {
    if (methodLabel != null && methodLabel!.isNotEmpty) return methodLabel!;
    if (methodVi != null && methodVi!.isNotEmpty) return methodVi!;
    if (note != null && note!.isNotEmpty) return note!;
    return null;
  }

  /// Thông tin người báo cáo kèm mã nhân viên
  String get displayReporter {
    final name = reportedByName ?? 'Không rõ';
    if (reportedByEmployeeId != null && reportedByEmployeeId!.isNotEmpty) {
      return name;
    }
    return name;
  }

  /// Thông tin thợ sửa kèm mã nhân viên
  String? get displayFixer {
    if (fixedByName == null || fixedByName!.isEmpty) return null;
    if (fixedByEmployeeId != null && fixedByEmployeeId!.isNotEmpty) {
      return '$fixedByName ($fixedByEmployeeId)';
    }
    return fixedByName;
  }

  factory BreakdownListItem.fromJson(Map<String, dynamic> json) {
    return BreakdownListItem(
      uuid: _str(json, ['uuid', 'id', 'report_id']),
      machineId: _str(json, ['machine_id', 'equipment_code', 'code']),
      equipmentUuid: _str(json, ['equipment_uuid', 'uuid']),
      shift: _str(json, ['shift']),
      status: _str(json, ['status', 'repair_status']),
      description: _str(json, ['description', 'problem', 'desc']),
      createdAt: _str(json, ['created_at', 'reported_at', 'report_date']),
      updatedAt: _str(json, ['updated_at']),
      issueCode: _str(json, ['issue_code']),
      issueVi: _str(json, ['issue_vi']),
      issueCn: _str(json, ['issue_cn']),
      issueLabel: _str(json, ['issue_label']),
      issueCodes: _str(json, ['issue_codes']),
      family: _str(json, ['family', 'family_name']),
      category: _str(json, ['category', 'category_name']),
      reportedByName: _str(json, [
        'reported_by_name',
        'reporter_name',
        'fullname',
      ]),
      reportedByEmployeeId: _str(json, [
        'reported_by_employee_id',
        'reported_by',
        'reporter_id',
      ]),
      reporterId: _str(json, ['reporter_id', 'user_id']),
      maintenanceUuid: _str(json, ['maintenance_uuid']),
      note: _str(json, ['note', 'notes', 'remark']),
      fixedAt: _str(json, ['fixed_at', 'repaired_at', 'completed_at']),
      methodCode: _str(json, ['method_code']),
      methodVi: _str(json, ['method_vi']),
      methodCn: _str(json, ['method_cn']),
      methodLabel: _str(json, ['method_label']),
      methodCodes: _str(json, ['method_codes']),
      fixedByName: _str(json, [
        'fixed_by_name',
        'repaired_by_name',
        'technician_name',
      ]),
      fixedByEmployeeId: _str(json, [
        'fixed_by_employee_id',
        'repaired_by',
        'technician_id',
      ]),
      fixerId: _str(json, ['fixer_id']),
    );
  }

  static String? _str(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString().trim();
      }
    }
    return null;
  }
}

class BreakdownListResponse {
  final List<BreakdownListItem> data;
  final bool success;
  final int? total;
  final int? totalPages;
  final int? page;
  final int? limit;

  const BreakdownListResponse({
    required this.data,
    required this.success,
    this.total,
    this.totalPages,
    this.page,
    this.limit,
  });

  factory BreakdownListResponse.fromJson(Map<String, dynamic> json) {
    List<BreakdownListItem> items = [];

    final raw =
        json['data'] ?? json['reports'] ?? json['items'] ?? json['result'];
    if (raw is List) {
      items = raw
          .whereType<Map<String, dynamic>>()
          .map((e) => BreakdownListItem.fromJson(e))
          .toList();
    }

    if (items.isEmpty && json.containsKey('0')) {
      items = (json.values.toList())
          .whereType<Map<String, dynamic>>()
          .map((e) => BreakdownListItem.fromJson(e))
          .toList();
    }

    final success =
        json['status']?.toString() == 'success' ||
        json['status']?.toString() == 'ok' ||
        json['success'] == true;

    return BreakdownListResponse(
      data: items,
      success: success,
      total: _parseInt(json, ['total_items', 'total', 'total_count', 'count']),
      totalPages: _parseInt(json, ['total_pages', 'pages', 'last_page']),
      page: _parseInt(json, ['page', 'current_page']),
      limit: _parseInt(json, ['limit', 'per_page', 'page_size']),
    );
  }

  static int? _parseInt(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v is int) return v;
      if (v is String) return int.tryParse(v);
    }
    return null;
  }
}
