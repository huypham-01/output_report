import 'package:flutter/material.dart';
import '../../../core/utils/result.dart';
import '../../../data/models/production_report_request_dto.dart';
import '../../../domain/usecases/submit_report_usecase.dart';

class ProductionReportProvider extends ChangeNotifier {
  final SubmitReportUseCase submitReportUseCase;

  ProductionReportProvider(this.submitReportUseCase);

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _submitError;
  String? get submitError => _submitError;

  /// Validate dữ liệu trước khi hiện OTP dialog.
  /// Trả về null nếu hợp lệ, trả về thông báo lỗi nếu không hợp lệ.
  String? validateBeforeOtp({
    required String? workOrderId,
    required String? shift,
    required String cartonBarcode,
    required String reportedQuantityText,
  }) {
    if (workOrderId == null || workOrderId.isEmpty) {
      return 'Vui lòng chọn Work Order.';
    }
    if (shift == null || shift.isEmpty) {
      return 'Vui lòng chọn ca làm việc.';
    }
    if (cartonBarcode.isEmpty) {
      return 'Vui lòng quét mã thùng carton.';
    }
    if (reportedQuantityText.isEmpty) {
      return 'Vui lòng nhập số lượng.';
    }
    final reportedQty = int.tryParse(reportedQuantityText);
    if (reportedQty == null || reportedQty <= 0) {
      return 'Số lượng phải lớn hơn 0 (chỉ nhập số nguyên dương).';
    }
    return null;
  }

  /// Gọi UseCase để Submit báo cáo (đã có OTP).
  Future<bool> submitReport({
    required String? workOrderId,
    required String? shift,
    required String cartonBarcode,
    required String reportedQuantityText,
    required String otp,
    required String notes,
  }) async {
    // 1. Reset state
    _submitError = null;
    notifyListeners();

    // 2. Validate
    final validationError = validateBeforeOtp(
      workOrderId: workOrderId,
      shift: shift,
      cartonBarcode: cartonBarcode,
      reportedQuantityText: reportedQuantityText,
    );
    if (validationError != null) {
      _submitError = validationError;
      notifyListeners();
      return false;
    }

    final reportedQty = int.parse(reportedQuantityText);

    // 3. Set loading state
    _isSubmitting = true;
    notifyListeners();

    // 4. Gọi UseCase
    final request = ProductionReportRequestDto(
      workOrderId: workOrderId!,
      shift: shift!,
      cartonBarcode: cartonBarcode,
      reportedQuantity: reportedQty,
      otp: otp,
      notes: notes,
    );

    final result = await submitReportUseCase.call(request);

    // 5. Xử lý kết quả
    _isSubmitting = false;

    return result.when(
      onSuccess: (success) {
        if (success) {
          return true;
        } else {
          _submitError = 'Báo cáo thất bại (Lỗi không xác định)';
          notifyListeners();
          return false;
        }
      },
      onFailure: (message) {
        _submitError = message;
        notifyListeners();
        return false;
      },
    );
  }
}
