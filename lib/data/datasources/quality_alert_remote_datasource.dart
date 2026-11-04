import '../../core/network/api_client.dart';
import '../models/quality_alert_dto.dart';
import '../models/quality_alert_submit_dto.dart';

abstract class QualityAlertRemoteDatasource {
  Future<QualityAlertResponse> getQualityAlerts({int page = 1});
  Future<bool> submitQualityAlert(QualityAlertSubmitRequest request);
}

class QualityAlertRemoteDatasourceImpl implements QualityAlertRemoteDatasource {
  final ApiClient apiClient;

  QualityAlertRemoteDatasourceImpl(this.apiClient);

  @override
  Future<QualityAlertResponse> getQualityAlerts({int page = 1}) async {
    final response = await apiClient.get(
      'http://192.168.110.2/web_develop/ipqc/backend/',
      queryParameters: {
        'c': 'QualityAlert',
        'm': 'index',
        'page': page,
      },
    );
    return QualityAlertResponse.fromJson(response);
  }

  @override
  Future<bool> submitQualityAlert(QualityAlertSubmitRequest request) async {
    final response = await apiClient.post(
      'http://192.168.110.2/web_develop/ipqc/backend/',
      queryParameters: {
        'c': 'QualityAlert',
        'm': 'update',
        'id': request.alertId,
      },
      data: request.toJson(),
    );

    if (response.containsKey('success')) {
      return response['success'] == true;
    }
    return true;
  }
}
