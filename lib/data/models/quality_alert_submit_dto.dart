/// Model cho việc nhập lỗi hàng hư sau khi sửa
class ReworkDefectInput {
  String defectName;
  int quantity;

  ReworkDefectInput({
    this.defectName = '',
    this.quantity = 0,
  });

  Map<String, dynamic> toJson() => {
        'defect_name': defectName,
        'quantity': quantity,
        'name': defectName,
        'pieces': quantity,
      };

  factory ReworkDefectInput.fromJson(Map<String, dynamic> json) =>
      ReworkDefectInput(
        defectName: json['defect_name']?.toString() ??
            json['name']?.toString() ??
            '',
        quantity: (json['quantity'] as int?) ?? (json['pieces'] as int?) ?? 0,
      );
}

/// DTO gửi dữ liệu xử lý phản ánh chất lượng
class QualityAlertSubmitRequest {
  final String alertId;
  final String code;
  final String causeAnalysis;
  final String preventionMethod;
  final String completedAt;
  final List<ReworkDefectInput> reworkDefects;

  const QualityAlertSubmitRequest({
    required this.alertId,
    required this.code,
    required this.causeAnalysis,
    required this.preventionMethod,
    required this.completedAt,
    required this.reworkDefects,
  });

  Map<String, dynamic> toJson() => {
        'id': alertId,
        'alert_id': alertId,
        'code': code,
        'cause_analysis': causeAnalysis,
        'prevention_method': preventionMethod,
        'completed_at': completedAt,
        'rework_defects': reworkDefects.map((d) => d.toJson()).toList(),
        'actions': [
          {
            'cause': causeAnalysis,
            'prevention': preventionMethod,
            'completed_at': completedAt,
            'rework_defects': reworkDefects.map((d) => d.toJson()).toList(),
          }
        ],
      };
}
