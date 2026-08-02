import 'package:flutter/material.dart';
import '../../../core/utils/result.dart';
import '../../../domain/entities/work_order_entity.dart';
import '../../../domain/usecases/get_work_orders_usecase.dart';

/// State enum để phân biệt trạng thái tải dữ liệu.
enum WorkOrderStatus { initial, loading, success, failure }

/// Provider quản lý toàn bộ state liên quan đến danh sách công đơn.
/// UI chỉ được gọi [loadWorkOrders()] / [searchWorkOrders()] và lắng nghe các getter bên dưới.
class WorkOrderProvider extends ChangeNotifier {
  final GetWorkOrdersUseCase _getWorkOrdersUseCase;

  WorkOrderProvider(this._getWorkOrdersUseCase);

  WorkOrderStatus _status = WorkOrderStatus.initial;
  WorkOrderStatus get status => _status;

  List<WorkOrderEntity> _workOrders = [];
  List<WorkOrderEntity> get workOrders => _workOrders;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == WorkOrderStatus.loading;
  bool get hasError => _status == WorkOrderStatus.failure;
  bool get hasData => _status == WorkOrderStatus.success && _workOrders.isNotEmpty;

  /// Gọi UseCase để lấy danh sách công đơn từ API (không filter search).
  ///
  /// Thêm tham số [status] để UI có thể yêu cầu các trạng thái công đơn khác (ví dụ: 'open', 'close').
  Future<void> loadWorkOrders({
    String status = 'open',
    String? reportDate,
    String? reportDateFrom,
    String? reportDateTo,
    String? search,
  }) async {
    if (_status == WorkOrderStatus.loading) return; // Tránh gọi trùng lặp

    _status = WorkOrderStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _getWorkOrdersUseCase(
      status: status,
      // reportDate: reportDate,
      // reportDateFrom: reportDateFrom,
      // reportDateTo: reportDateTo,
      search: search,
    );

    switch (result) {
      case Success<List<WorkOrderEntity>> s:
        _workOrders = s.data;
        _status = WorkOrderStatus.success;
      case Failure<List<WorkOrderEntity>> f:
        _errorMessage = f.message;
        _status = WorkOrderStatus.failure;
    }

    notifyListeners();
  }

  /// Gọi UseCase để tìm kiếm công đơn theo [query].
  Future<void> searchWorkOrders(String query) async {
    _status = WorkOrderStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _getWorkOrdersUseCase(
      search: query.trim().isEmpty ? null : query.trim(),
    );

    switch (result) {
      case Success<List<WorkOrderEntity>> s:
        _workOrders = s.data;
        _status = WorkOrderStatus.success;
      case Failure<List<WorkOrderEntity>> f:
        _errorMessage = f.message;
        _status = WorkOrderStatus.failure;
    }

    notifyListeners();
  }
}
