import '../../core/utils/result.dart';
import '../entities/work_order_entity.dart';
import '../repositories/work_order_repository.dart';

/// UseCase: Lấy danh sách công đơn từ API.
/// Là cầu nối duy nhất giữa tầng Presentation và tầng Data.
class GetWorkOrdersUseCase {
  final WorkOrderRepository _repository;

  const GetWorkOrdersUseCase(this._repository);

  /// Gọi repository để lấy danh sách công đơn.
  Future<Result<List<WorkOrderEntity>>> call({
    int perPage = 500,
    String sortBy = 'due_date',
    String sortDir = 'asc',
    String? search,
    String status = 'open',
  }) {
    return _repository.getWorkOrders(
      perPage: perPage,
      sortBy: sortBy,
      sortDir: sortDir,
      search: search,
      status: status,
    );
  }
}
