class ProductionReportRequestDto {
  final String workOrderId;
  final String shift;
  final String cartonBarcode;
  final int reportedQuantity;
  final String otp;
  final String notes;

  ProductionReportRequestDto({
    required this.workOrderId,
    required this.shift,
    required this.cartonBarcode,
    required this.reportedQuantity,
    required this.otp,
    required this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'work_order_id': workOrderId,
      'shift': shift,
      'carton_barcode': cartonBarcode,
      'reported_quantity': reportedQuantity,
      'otp': otp,
      'notes': notes,
    };
  }

  factory ProductionReportRequestDto.fromJson(Map<String, dynamic> json) {
    return ProductionReportRequestDto(
      workOrderId: json['work_order_id'] ?? '',
      shift: json['shift'] ?? '',
      cartonBarcode: json['carton_barcode'] ?? '',
      reportedQuantity: json['reported_quantity'] ?? 0,
      otp: json['otp'] ?? '',
      notes: json['notes'] ?? '',
    );
  }
}
