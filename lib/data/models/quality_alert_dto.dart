/// DTO cho phản ánh / cảnh báo chất lượng IPQC (QualityAlert)
class QualityAlertResponse {
  final bool success;
  final List<QualityAlertItem> data;
  final QualityAlertMeta? meta;

  const QualityAlertResponse({
    required this.success,
    required this.data,
    this.meta,
  });

  factory QualityAlertResponse.fromJson(Map<String, dynamic> json) {
    return QualityAlertResponse(
      success: json['success'] == true,
      data: (json['data'] as List<dynamic>?)
              ?.map(
                (item) =>
                    QualityAlertItem.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      meta: json['meta'] != null && json['meta'] is Map<String, dynamic>
          ? QualityAlertMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }
}

class QualityAlertMeta {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  const QualityAlertMeta({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory QualityAlertMeta.fromJson(Map<String, dynamic> json) {
    return QualityAlertMeta(
      currentPage: json['current_page'] as int? ?? 1,
      perPage: json['per_page'] as int? ?? 25,
      total: json['total'] as int? ?? 0,
      lastPage: json['last_page'] as int? ?? 1,
    );
  }
}

class QualityAlertItem {
  final String id;
  final String code;
  final String status;
  final String? type;
  final String? department;
  final String? product;
  final String? equipment;
  final String? detectedAt;
  final String? pcn;
  final String? lotNo;
  final dynamic quantity;
  final dynamic lotQuantity;
  final String? problem;
  final String? reporter;
  final String? reportedAt;
  final String? lineLeader;
  final String? disposition;
  final bool recurring;
  final String? reinspection;
  final List<dynamic> actions;
  final List<dynamic> reworkDefects;
  final String? handledBy;
  final String? handledAt;
  final bool supervisorConfirmed;
  final String? supervisorConfirmedBy;
  final String? supervisorConfirmedAt;
  final String? effectiveness;
  final String? responsibleOpinion;
  final String? responsibleOpinionBy;
  final String? responsibleOpinionAt;
  final String? gmOpinion;
  final String? gmOpinionBy;
  final String? gmOpinionAt;
  final String? createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;
  final QualityAlertInspection? inspection;
  final List<DefectStatItem> defectStats;

  const QualityAlertItem({
    required this.id,
    required this.code,
    required this.status,
    this.type,
    this.department,
    this.product,
    this.equipment,
    this.detectedAt,
    this.pcn,
    this.lotNo,
    this.quantity,
    this.lotQuantity,
    this.problem,
    this.reporter,
    this.reportedAt,
    this.lineLeader,
    this.disposition,
    this.recurring = false,
    this.reinspection,
    this.actions = const [],
    this.reworkDefects = const [],
    this.handledBy,
    this.handledAt,
    this.supervisorConfirmed = false,
    this.supervisorConfirmedBy,
    this.supervisorConfirmedAt,
    this.effectiveness,
    this.responsibleOpinion,
    this.responsibleOpinionBy,
    this.responsibleOpinionAt,
    this.gmOpinion,
    this.gmOpinionBy,
    this.gmOpinionAt,
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
    this.inspection,
    this.defectStats = const [],
  });

  factory QualityAlertItem.fromJson(Map<String, dynamic> json) {
    return QualityAlertItem(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      status: json['status']?.toString() ?? 'issued',
      type: json['type']?.toString(),
      department: json['department']?.toString(),
      product: json['product']?.toString(),
      equipment: json['equipment']?.toString(),
      detectedAt: json['detected_at']?.toString(),
      pcn: json['pcn']?.toString(),
      lotNo: json['lot_no']?.toString(),
      quantity: json['quantity'],
      lotQuantity: json['lot_quantity'],
      problem: json['problem']?.toString(),
      reporter: json['reporter']?.toString(),
      reportedAt: json['reported_at']?.toString(),
      lineLeader: json['line_leader']?.toString(),
      disposition: json['disposition']?.toString(),
      recurring: json['recurring'] == true,
      reinspection: json['reinspection']?.toString(),
      actions: (json['actions'] as List<dynamic>?) ?? [],
      reworkDefects: (json['rework_defects'] as List<dynamic>?) ?? [],
      handledBy: json['handled_by']?.toString(),
      handledAt: json['handled_at']?.toString(),
      supervisorConfirmed: json['supervisor_confirmed'] == true,
      supervisorConfirmedBy: json['supervisor_confirmed_by']?.toString(),
      supervisorConfirmedAt: json['supervisor_confirmed_at']?.toString(),
      effectiveness: json['effectiveness']?.toString(),
      responsibleOpinion: json['responsible_opinion']?.toString(),
      responsibleOpinionBy: json['responsible_opinion_by']?.toString(),
      responsibleOpinionAt: json['responsible_opinion_at']?.toString(),
      gmOpinion: json['gm_opinion']?.toString(),
      gmOpinionBy: json['gm_opinion_by']?.toString(),
      gmOpinionAt: json['gm_opinion_at']?.toString(),
      createdAt: json['created_at']?.toString(),
      createdBy: json['created_by']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      updatedBy: json['updated_by']?.toString(),
      inspection: json['inspection'] != null &&
              json['inspection'] is Map<String, dynamic>
          ? QualityAlertInspection.fromJson(
              json['inspection'] as Map<String, dynamic>,
            )
          : null,
      defectStats: (json['defect_stats'] as List<dynamic>?)
              ?.map(
                (item) => DefectStatItem.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  // ── Helper Getters ──────────────────────────────────────────────────────────
  String get displayEquipment =>
      (equipment != null && equipment!.isNotEmpty)
          ? equipment!
          : (inspection?.machine ?? 'Chưa rõ thiết bị');

  String get displayProduct =>
      (product != null && product!.isNotEmpty)
          ? product!
          : (inspection?.family ?? 'Chưa rõ sản phẩm');

  String get displayProblem =>
      (problem != null && problem!.isNotEmpty) ? problem! : 'Chưa ghi rõ vấn đề';

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'issued':
        return 'Mới phát hành';
      case 'in_progress':
      case 'handling':
        return 'Đang xử lý';
      case 'resolved':
        return 'Đã xử lý';
      case 'closed':
        return 'Đã đóng';
      default:
        return status;
    }
  }

  String get dispositionLabel {
    if (disposition == null || disposition!.isEmpty) return 'Chưa phân loại';
    switch (disposition!.toLowerCase()) {
      case 'rework':
        return 'Làm lại (Rework)';
      case 'quarantine':
        return 'Cách ly (Quarantine)';
      case 'scrap':
        return 'Hủy (Scrap)';
      case 'accept':
        return 'Chấp nhận (Accept)';
      default:
        return disposition!;
    }
  }

  String get reinspectionLabel {
    if (reinspection == null || reinspection!.isEmpty) return '';
    switch (reinspection!.toLowerCase()) {
      case 'ok':
        return 'Tái kiểm OK';
      case 'not_needed':
        return 'Không cần tái kiểm';
      case 'ng':
        return 'Tái kiểm NG';
      default:
        return reinspection!;
    }
  }
}

class QualityAlertInspection {
  final String id;
  final String code;
  final String? process;
  final String? machine;
  final String? client;
  final String? family;
  final String? shift;
  final String? productionDate;
  final String? inspectedAt;
  final String? inspector;
  final String? result;
  final int? sampleSize;
  final InspectionCounts? counts;

  const QualityAlertInspection({
    required this.id,
    required this.code,
    this.process,
    this.machine,
    this.client,
    this.family,
    this.shift,
    this.productionDate,
    this.inspectedAt,
    this.inspector,
    this.result,
    this.sampleSize,
    this.counts,
  });

  factory QualityAlertInspection.fromJson(Map<String, dynamic> json) {
    return QualityAlertInspection(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      process: json['process']?.toString(),
      machine: json['machine']?.toString(),
      client: json['client']?.toString(),
      family: json['family']?.toString(),
      shift: json['shift']?.toString(),
      productionDate: json['production_date']?.toString(),
      inspectedAt: json['inspected_at']?.toString(),
      inspector: json['inspector']?.toString(),
      result: json['result']?.toString(),
      sampleSize: json['sample_size'] as int?,
      counts: json['counts'] != null && json['counts'] is Map<String, dynamic>
          ? InspectionCounts.fromJson(json['counts'] as Map<String, dynamic>)
          : null,
    );
  }
}

class InspectionCounts {
  final int critical;
  final int major;
  final int minor;

  const InspectionCounts({
    this.critical = 0,
    this.major = 0,
    this.minor = 0,
  });

  factory InspectionCounts.fromJson(Map<String, dynamic> json) {
    return InspectionCounts(
      critical: json['critical'] as int? ?? 0,
      major: json['major'] as int? ?? 0,
      minor: json['minor'] as int? ?? 0,
    );
  }
}

class DefectStatItem {
  final String? severity;
  final String? code;
  final DefectName? name;
  final int? pieces;

  const DefectStatItem({
    this.severity,
    this.code,
    this.name,
    this.pieces,
  });

  factory DefectStatItem.fromJson(Map<String, dynamic> json) {
    return DefectStatItem(
      severity: json['severity']?.toString(),
      code: json['code']?.toString(),
      name: json['name'] != null && json['name'] is Map<String, dynamic>
          ? DefectName.fromJson(json['name'] as Map<String, dynamic>)
          : null,
      pieces: json['pieces'] as int?,
    );
  }

  String get displayName =>
      name?.vi ?? name?.en ?? name?.zh ?? code ?? 'Lỗi không xác định';
}

class DefectName {
  final String? vi;
  final String? en;
  final String? zh;

  const DefectName({this.vi, this.en, this.zh});

  factory DefectName.fromJson(Map<String, dynamic> json) {
    return DefectName(
      vi: json['vi']?.toString(),
      en: json['en']?.toString(),
      zh: json['zh']?.toString(),
    );
  }
}
