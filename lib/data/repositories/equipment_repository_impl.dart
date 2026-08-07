import '../../domain/entities/equipment_entity.dart';
import '../../domain/repositories/equipment_repository.dart';
import '../datasources/equipment_remote_datasource.dart';

class EquipmentRepositoryImpl implements EquipmentRepository {
  final EquipmentRemoteDatasource remoteDatasource;

  EquipmentRepositoryImpl(this.remoteDatasource);

  @override
  Future<EquipmentEntity> getEquipmentInfo(String machineId) async {
    final equipment = await remoteDatasource.getEquipmentByMachineId(machineId);
    return equipment.toEntity();
  }
}
