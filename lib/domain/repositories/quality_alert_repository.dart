import '../../data/models/quality_alert_dto.dart';
import '../../data/models/quality_alert_submit_dto.dart';

abstract class QualityAlertRepository {
  Future<QualityAlertResponse> getQualityAlerts({int page = 1});
  Future<bool> submitQualityAlert(QualityAlertSubmitRequest request);
}
