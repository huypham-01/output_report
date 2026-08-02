import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart' hide Failure;
import '../../core/utils/result.dart';
import '../../domain/entities/work_order_entity.dart';
import '../../domain/repositories/work_order_repository.dart';
import '../datasources/work_order_remote_datasource.dart';

/// Triển khai [WorkOrderRepository].
/// Gọi Datasource, bắt Exception và chuyển thành [Result].
class WorkOrderRepositoryImpl implements WorkOrderRepository {
  final WorkOrderRemoteDatasource _datasource;

  const WorkOrderRepositoryImpl(this._datasource);

  @override
  Future<Result<List<WorkOrderEntity>>> getWorkOrders({
    int perPage = 500,
    String sortBy = 'due_date',
    String sortDir = 'asc',
    String? search,
    String status = 'open',
  }) async {
    try {
      final dtos = await _datasource.getWorkOrders(
        perPage: perPage,
        sortBy: sortBy,
        sortDir: sortDir,
        search: search,
        status: status,
      );
      return Success(dtos);
    } on UnauthorizedException catch (e) {
      return Failure(UnauthorizedFailure(e.message).message);
    } on NetworkException catch (e) {
      return Failure(NetworkFailure(e.message).message);
    } on ServerException catch (e) {
      return Failure(ServerFailure(e.message).message);
    } catch (e) {
      return Failure(ServerFailure(e.toString()).message);
    }
  }
}
