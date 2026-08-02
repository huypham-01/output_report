import '../../domain/entities/work_order_entity.dart';

/// DTO (Data Transfer Object) tại tầng Data.
/// Chịu trách nhiệm parse JSON từ API và convert sang [WorkOrderEntity].
class WorkOrderDto extends WorkOrderEntity {
  const WorkOrderDto({
    required super.id,
    required super.status,
    required super.priority,
    required super.workOrder,
    required super.demandWk,
    required super.dueDate,
    required super.materialNumber,
    required super.pcn,
    required super.family,
    required super.type,
    required super.materialDescription,
    required super.orderQuantityCtn,
    required super.ctnPcs,
    required super.unit,
    required super.client,
    required super.completedCtn,
    required super.balanceCtn,
    required super.orderPcs,
    required super.completedPcs,
    required super.balancePcs,
    super.completedDate,
    super.hitMiss,
    required super.adjustmentCtn,
    required super.closedManually,
    super.closeReason,
  });

  factory WorkOrderDto.fromJson(Map<String, dynamic> json) {
    return WorkOrderDto(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      priority: json['priority'] as int? ?? 0,
      workOrder: json['work_order']?.toString() ?? '',
      demandWk: json['demand_wk']?.toString() ?? '',
      dueDate: json['due_date']?.toString() ?? '',
      materialNumber: json['material_number']?.toString() ?? '',
      pcn: json['pcn']?.toString() ?? '',
      family: json['family']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      materialDescription: json['material_description']?.toString() ?? '',
      orderQuantityCtn: json['order_quantity_ctn'] as int? ?? 0,
      ctnPcs: json['ctn_pcs'] as int? ?? 0,
      unit: json['unit']?.toString() ?? '',
      client: json['client']?.toString() ?? '',
      completedCtn: json['completed_ctn'] as int? ?? 0,
      balanceCtn: json['balance_ctn'] as int? ?? 0,
      orderPcs: json['order_pcs'] as int? ?? 0,
      completedPcs: json['completed_pcs'] as int? ?? 0,
      balancePcs: json['balance_pcs'] as int? ?? 0,
      completedDate: json['completed_date']?.toString(),
      hitMiss: json['hit_miss']?.toString(),
      adjustmentCtn: json['adjustment_ctn'] as int? ?? 0,
      closedManually: json['closed_manually'] as bool? ?? false,
      closeReason: json['close_reason']?.toString(),
    );
  }
}
