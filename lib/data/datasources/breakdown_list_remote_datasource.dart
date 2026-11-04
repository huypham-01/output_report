import '../../core/network/api_client.dart';
import '../models/breakdown_list_dto.dart';

abstract class BreakdownListRemoteDatasource {
  Future<BreakdownListResponse> getAllReports({
    int page = 1,
    int limit = 100,
    String sortDir = 'desc',
  });

  Future<BreakdownListResponse> getOnWaitReports({
    int page = 1,
    int limit = 50,
    String sortDir = 'desc',
  });
}

class BreakdownListRemoteDatasourceImpl
    implements BreakdownListRemoteDatasource {
  final ApiClient apiClient;

  BreakdownListRemoteDatasourceImpl(this.apiClient);

  @override
  Future<BreakdownListResponse> getAllReports({
    int page = 1,
    int limit = 100,
    String sortDir = 'desc',
  }) async {
    final response = await apiClient.get(
      'http://192.168.110.7/cmms/cip3/index.php',
      queryParameters: {
        'c': 'BreakdownController',
        'm': 'getAllReports',
        'page': page,
        'limit': limit,
        'sort_dir': sortDir,
      },
    );
    return BreakdownListResponse.fromJson(response);
  }

  @override
  Future<BreakdownListResponse> getOnWaitReports({
    int page = 1,
    int limit = 50,
    String sortDir = 'desc',
  }) async {
    final response = await apiClient.get(
      'http://192.168.110.7/cmms/cip3/index.php',
      queryParameters: {
        'c': 'BreakdownController',
        'm': 'getOnWaitReports',
        'page': page,
        'limit': limit,
        'sort_dir': sortDir,
      },
    );
    return BreakdownListResponse.fromJson(response);
  }
}
