import '../../domain/repositories/quality_alert_repository.dart';
import '../datasources/quality_alert_remote_datasource.dart';
import '../models/quality_alert_dto.dart';
import '../models/quality_alert_submit_dto.dart';

class QualityAlertRepositoryImpl implements QualityAlertRepository {
  final QualityAlertRemoteDatasource remoteDatasource;

  QualityAlertRepositoryImpl(this.remoteDatasource);

  @override
  Future<QualityAlertResponse> getQualityAlerts({int page = 1}) {
    return remoteDatasource.getQualityAlerts(page: page);
  }

  @override
  Future<bool> submitQualityAlert(QualityAlertSubmitRequest request) {
    return remoteDatasource.submitQualityAlert(request);
  }
}
