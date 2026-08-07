import '../../domain/repositories/incident_repository.dart';
import '../datasources/incident_remote_datasource.dart';

class IncidentRepositoryImpl implements IncidentRepository {
  final IncidentRemoteDatasource remoteDatasource;

  IncidentRepositoryImpl(this.remoteDatasource);

  @override
  Future<void> reportIncident(String equipmentUuid) {
    return remoteDatasource.reportIncident(equipmentUuid);
  }
}
