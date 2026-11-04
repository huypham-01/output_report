import '../../data/models/quality_alert_dto.dart';
import '../repositories/quality_alert_repository.dart';

class GetQualityAlertsUseCase {
  final QualityAlertRepository repository;

  GetQualityAlertsUseCase(this.repository);

  Future<QualityAlertResponse> call({int page = 1}) {
    return repository.getQualityAlerts(page: page);
  }
}
