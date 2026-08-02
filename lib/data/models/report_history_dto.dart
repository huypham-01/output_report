class ReportHistoryItem {
  final String? id;
  final String? workOrderId;
  final String? workOrder;
  final String? demandWk;
  final String? materialNumber;
  final String? currentDateTime;
  final String? reportDate;
  final String? fullName;
  final String? employeeCode;
  final String? shift;
  final String? cartonBarcode;
  final int? reportedQuantity;
  final String? reportedUnit;
  final int? quantityCtn;
  final int? quantityPcs;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;
  final int? orderQuantityCtn;

  ReportHistoryItem({
    this.id,
    this.workOrderId,
    this.workOrder,
    this.demandWk,
    this.materialNumber,
    this.currentDateTime,
    this.reportDate,
    this.fullName,
    this.employeeCode,
    this.shift,
    this.cartonBarcode,
    this.reportedQuantity,
    this.reportedUnit,
    this.quantityCtn,
    this.quantityPcs,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.orderQuantityCtn,
  });

  factory ReportHistoryItem.fromJson(Map<String, dynamic> json) {
    return ReportHistoryItem(
      id: json['id'] as String?,
      workOrderId: json['work_order_id'] as String?,
      workOrder: json['work_order'] as String?,
      demandWk: json['demand_wk'] as String?,
      materialNumber: json['material_number'] as String?,
      currentDateTime: json['current_date_time'] as String?,
      reportDate: json['report_date'] as String?,
      fullName: json['fullname'] as String?,
      employeeCode: json['employee_code'] as String?,
      shift: json['shift'] as String?,
      cartonBarcode: json['carton_barcode'] as String?,
      reportedQuantity: json['reported_quantity'] as int?,
      reportedUnit: json['reported_unit'] as String?,
      quantityCtn: json['quantity_ctn'] as int?,
      quantityPcs: json['quantity_pcs'] as int?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      orderQuantityCtn: json['order_quantity_ctn'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'work_order_id': workOrderId,
      'work_order': workOrder,
      'demand_wk': demandWk,
      'material_number': materialNumber,
      'current_date_time': currentDateTime,
      'report_date': reportDate,
      'fullname': fullName,
      'employee_code': employeeCode,
      'shift': shift,
      'carton_barcode': cartonBarcode,
      'reported_quantity': reportedQuantity,
      'reported_unit': reportedUnit,
      'quantity_ctn': quantityCtn,
      'quantity_pcs': quantityPcs,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'order_quantity_ctn': orderQuantityCtn,
    };
  }
}

class ReportHistoryResponse {
  final List<ReportHistoryItem> data;
  final bool success;

  ReportHistoryResponse({required this.data, required this.success});

  factory ReportHistoryResponse.fromJson(Map<String, dynamic> json) {
    return ReportHistoryResponse(
      data:
          (json['data'] as List<dynamic>?)
              ?.map(
                (e) => ReportHistoryItem.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      success: json['success'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'data': data.map((e) => e.toJson()).toList(), 'success': success};
  }
}
