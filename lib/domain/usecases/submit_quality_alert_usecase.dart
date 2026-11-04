import '../../data/models/quality_alert_submit_dto.dart';
import '../repositories/quality_alert_repository.dart';

class SubmitQualityAlertUseCase {
  final QualityAlertRepository repository;

  SubmitQualityAlertUseCase(this.repository);

  Future<bool> call(QualityAlertSubmitRequest request) {
    return repository.submitQualityAlert(request);
  }
}
