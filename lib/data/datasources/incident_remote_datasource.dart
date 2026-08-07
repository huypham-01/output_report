import '../../core/errors/exceptions.dart';
import '../../core/network/api_client.dart';

abstract class IncidentRemoteDatasource {
  Future<void> reportIncident(String equipmentUuid);
}

class IncidentRemoteDatasourceImpl implements IncidentRemoteDatasource {
  final ApiClient apiClient;

  IncidentRemoteDatasourceImpl(this.apiClient);

  @override
  Future<void> reportIncident(String equipmentUuid) async {
    final response = await apiClient.post(
      'http://192.168.110.2/web_develop/cmms/cip3/index.php',
      queryParameters: {'c': 'BreakdownController', 'm': 'report'},
      data: {'equipment_uuid': equipmentUuid},
    );

    if (response['status']?.toString() != 'success') {
      throw ServerException(
        response['message']?.toString() ?? 'Không gửi được báo lỗi sự cố máy',
      );
    }
  }
}
