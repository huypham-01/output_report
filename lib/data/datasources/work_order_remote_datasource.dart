import '../../core/errors/exceptions.dart';
import '../../core/network/api_client.dart';
import '../../core/network/base_response.dart';
import '../models/work_order_dto.dart';

/// Abstract contract cho WorkOrder Datasource tầng Data.
abstract class WorkOrderRemoteDatasource {
  /// Gọi API và trả về danh sách [WorkOrderDto].
  /// Ném [ServerException] hoặc [NetworkException] khi thất bại.
  Future<List<WorkOrderDto>> getWorkOrders({
    int perPage = 500,
    String sortBy = 'due_date',
    String sortDir = 'asc',
    String? search,
    String status,
  });
}

/// Triển khai cụ thể, gọi API qua [ApiClient].
class WorkOrderRemoteDatasourceImpl implements WorkOrderRemoteDatasource {
  final ApiClient _apiClient;

  const WorkOrderRemoteDatasourceImpl(this._apiClient);

  @override
  Future<List<WorkOrderDto>> getWorkOrders({
    int perPage = 500,
    String sortBy = 'due_date',
    String sortDir = 'asc',
    String? search,
    String status = 'open',
  }) async {
    final queryParameters = <String, dynamic>{
      'c': 'WorkOrder',
      'm': 'index',
      'per_page': perPage,
      'sort_by': sortBy,
      'sort_dir': sortDir,
      'status': status,
    };

    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }

    final json = await _apiClient.get('', queryParameters: queryParameters);

    final response = BaseListResponse.fromJson(json, WorkOrderDto.fromJson);

    if (!response.success) {
      throw const ServerException('API trả về thất bại');
    }

    return response.data;
  }
}
