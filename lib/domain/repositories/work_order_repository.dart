import '../../core/utils/result.dart';
import '../entities/work_order_entity.dart';

/// Abstract contract (interface) cho WorkOrder Repository tại tầng Domain.
/// Tầng Domain chỉ biết về interface này, không biết đến việc triển khai cụ thể.
abstract class WorkOrderRepository {
  /// Lấy danh sách công đơn, sắp xếp theo [sortBy] và hướng [sortDir].
  /// Tùy chọn lọc theo [search].
  Future<Result<List<WorkOrderEntity>>> getWorkOrders({
    int perPage = 500,
    String sortBy = 'due_date',
    String sortDir = 'asc',
    String? search,
    String status,
  });
}
