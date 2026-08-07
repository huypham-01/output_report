import '../entities/equipment_entity.dart';

abstract class EquipmentRepository {
  Future<EquipmentEntity> getEquipmentInfo(String machineId);
}
