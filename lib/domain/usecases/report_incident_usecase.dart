import '../repositories/incident_repository.dart';

class ReportIncidentUseCase {
  final IncidentRepository repository;

  ReportIncidentUseCase(this.repository);

  Future<void> execute(String equipmentUuid) {
    return repository.reportIncident(equipmentUuid);
  }
}
