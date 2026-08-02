/// Entity thuộc tầng Domain - không phụ thuộc vào bất kỳ framework hay thư viện nào.
/// Đây là đối tượng thuần túy biểu diễn một Công đơn (Work Order).
class WorkOrderEntity {
  final String id;
  final String status;
  final int priority;
  final String workOrder;
  final String demandWk;
  final String dueDate;
  final String materialNumber;
  final String pcn;
  final String family;
  final String type;
  final String materialDescription;
  final int orderQuantityCtn;
  final int ctnPcs;
  final String unit;
  final String client;
  final int completedCtn;
  final int balanceCtn;
  final int orderPcs;
  final int completedPcs;
  final int balancePcs;
  final String? completedDate;
  final String? hitMiss;
  final int adjustmentCtn;
  final bool closedManually;
  final String? closeReason;

  const WorkOrderEntity({
    required this.id,
    required this.status,
    required this.priority,
    required this.workOrder,
    required this.demandWk,
    required this.dueDate,
    required this.materialNumber,
    required this.pcn,
    required this.family,
    required this.type,
    required this.materialDescription,
    required this.orderQuantityCtn,
    required this.ctnPcs,
    required this.unit,
    required this.client,
    required this.completedCtn,
    required this.balanceCtn,
    required this.orderPcs,
    required this.completedPcs,
    required this.balancePcs,
    this.completedDate,
    this.hitMiss,
    required this.adjustmentCtn,
    required this.closedManually,
    this.closeReason,
  });

  String get title => '$workOrder - $demandWk - $pcn';
}
