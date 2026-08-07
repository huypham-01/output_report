class EquipmentEntity {
  final String uuid;
  final String machineId;
  final String? category;
  final String? family;

  const EquipmentEntity({
    required this.uuid,
    required this.machineId,
    this.category,
    this.family,
  });
}