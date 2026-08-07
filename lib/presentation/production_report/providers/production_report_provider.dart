import 'package:flutter/material.dart';
import '../../../core/utils/result.dart';
import '../../../data/models/production_report_request_dto.dart';
import '../../../domain/usecases/submit_report_usecase.dart';
import '../../../domain/usecases/check_barcode_usecase.dart';

class ProductionReportProvider extends ChangeNotifier {
  final SubmitReportUseCase submitReportUseCase;
  final CheckBarcodeUseCase checkBarcodeUseCase;

  ProductionReportProvider(
      this.submitReportUseCase, this.checkBarcodeUseCase);

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _submitError;
  String? get submitError => _submitError;

  void clearError() {
    _submitError = null;
    notifyListeners();
  }

  bool _isCheckingBarcode = false;
  bool get isCheckingBarcode => _isCheckingBarcode;

  bool _isBarcodeValid = false;
  bool get isBarcodeValid => _isBarcodeValid;

  List<String> _pcnOptions = [];
  List<String> get pcnOptions => _pcnOptions;

  String? _selectedPcn;
  String? get selectedPcn => _selectedPcn;

  void setSelectedPcn(String? pcn) {
    _selectedPcn = pcn;
    notifyListeners();
  }

  void resetBarcodeState() {
    _isBarcodeValid = false;
    _pcnOptions = [];
    _selectedPcn = null;
    notifyListeners();
  }

  Future<void> checkBarcode(String? workOrderId, String barcode) async {
    if (workOrderId == null || workOrderId.isEmpty) {
      _submitError = 'Vui lòng chọn Work Order trước khi quét mã vạch.';
      resetBarcodeState();
      return;
    }
    if (barcode.isEmpty) {
      resetBarcodeState();
      return;
    }

    _isCheckingBarcode = true;
    _submitError = null;
    notifyListeners();

    final result = await checkBarcodeUseCase.call(workOrderId, barcode);

    _isCheckingBarcode = false;
    result.when(
      onSuccess: (data) {
        if (data.valid) {
          _isBarcodeValid = true;
          _pcnOptions = data.pcnOptions;
          if (_pcnOptions.isNotEmpty) {
            _selectedPcn = _pcnOptions.first;
          } else {
            _selectedPcn = null;
          }
        } else {
          _isBarcodeValid = false;
          _pcnOptions = [];
          _selectedPcn = null;
          _submitError = data.message ?? 'Mã vạch không hợp lệ.';
        }
      },
      onFailure: (message) {
        _isBarcodeValid = false;
        _pcnOptions = [];
        _selectedPcn = null;
        _submitError = message;
      },
    );

    notifyListeners();
  }

  /// Validate dữ liệu trước khi hiện OTP dialog.
  /// Trả về null nếu hợp lệ, trả về thông báo lỗi nếu không hợp lệ.
  String? validateBeforeOtp({
    required String? workOrderId,
    required String? workOrderPcn,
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
    if (!_isBarcodeValid) {
      return 'Mã vạch không hợp lệ. Vui lòng quét lại mã vạch.';
    }
    if (_selectedPcn == null || _selectedPcn != workOrderPcn) {
      return 'Mã hàng không trùng khớp';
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
    required String? workOrderPcn,
    required String? shift,
    required String cartonBarcode,
    required String reportedQuantityText,
    required String reportDate,
    required String otp,
    required String notes,
  }) async {
    // 1. Reset state
    _submitError = null;
    notifyListeners();

    // 2. Validate
    final validationError = validateBeforeOtp(
      workOrderId: workOrderId,
      workOrderPcn: workOrderPcn,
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
      reportDate: reportDate,
      otp: otp,
      notes: notes,
      pcn: _selectedPcn!,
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
