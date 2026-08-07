class ProductionReportRequestDto {
  final String workOrderId;
  final String shift;
  final String cartonBarcode;
  final int reportedQuantity;
  final String reportDate;
  final String otp;
  final String notes;
  final String pcn;

  ProductionReportRequestDto({
    required this.workOrderId,
    required this.shift,
    required this.cartonBarcode,
    required this.reportedQuantity,
    required this.reportDate,
    required this.otp,
    required this.notes,
    required this.pcn,
  });

  Map<String, dynamic> toJson() {
    return {
      'work_order_id': workOrderId,
      'shift': shift,
      'carton_barcode': cartonBarcode,
      'reported_quantity': reportedQuantity,
      'report_date': reportDate,
      'otp': otp,
      'notes': notes,
      'pcn': pcn,
    };
  }

  factory ProductionReportRequestDto.fromJson(Map<String, dynamic> json) {
    return ProductionReportRequestDto(
      workOrderId: json['work_order_id'] ?? '',
      shift: json['shift'] ?? '',
      cartonBarcode: json['carton_barcode'] ?? '',
      reportedQuantity: json['reported_quantity'] ?? 0,
      reportDate: json['report_date'] ?? '',
      otp: json['otp'] ?? '',
      notes: json['notes'] ?? '',
      pcn: json['pcn'] ?? '',
    );
  }
}
