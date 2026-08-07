import '../entities/equipment_entity.dart';
import '../repositories/equipment_repository.dart';

class GetEquipmentInfoUseCase {
  final EquipmentRepository repository;

  GetEquipmentInfoUseCase(this.repository);

  Future<EquipmentEntity> execute(String machineId) {
    return repository.getEquipmentInfo(machineId);
  }
}
