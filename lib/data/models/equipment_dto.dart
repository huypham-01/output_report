import '../../domain/entities/equipment_entity.dart';

class EquipmentDto {
  final String uuid;
  final String machineId;
  final String? category;
  final String? family;

  const EquipmentDto({
    required this.uuid,
    required this.machineId,
    this.category,
    this.family,
  });

  factory EquipmentDto.fromJson(Map<String, dynamic> json) {
    return EquipmentDto(
      uuid: json['uuid']?.toString() ?? '',
      machineId: json['machine_id']?.toString() ?? '',
      category: json['category']?.toString(),
      family: json['family']?.toString(),
    );
  }

  EquipmentEntity toEntity() {
    return EquipmentEntity(
      uuid: uuid,
      machineId: machineId,
      category: category,
      family: family,
    );
  }
}
