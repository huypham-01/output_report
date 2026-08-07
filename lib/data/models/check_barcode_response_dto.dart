class CheckBarcodeResponseDto {
  final bool success;
  final bool valid;
  final String status;
  final String? message;
  final String cartonBarcode;
  final bool masterCheckEnabled;
  final List<String> pcnOptions;
  final int alreadyReportedInThisWorkOrder;

  CheckBarcodeResponseDto({
    required this.success,
    required this.valid,
    required this.status,
    this.message,
    required this.cartonBarcode,
    required this.masterCheckEnabled,
    required this.pcnOptions,
    required this.alreadyReportedInThisWorkOrder,
  });

  factory CheckBarcodeResponseDto.fromJson(Map<String, dynamic> json) {
    return CheckBarcodeResponseDto(
      success: json['success'] as bool? ?? false,
      valid: json['valid'] as bool? ?? false,
      status: json['status'] as String? ?? '',
      message: json['message'] as String?,
      cartonBarcode: json['carton_barcode'] as String? ?? '',
      masterCheckEnabled: json['master_check_enabled'] as bool? ?? false,
      pcnOptions: (json['pcn_options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      alreadyReportedInThisWorkOrder:
          json['already_reported_in_this_work_order'] as int? ?? 0,
    );
  }
}
