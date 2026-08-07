import 'package:flutter/foundation.dart';

import '../../../domain/usecases/get_equipment_info_usecase.dart';
import '../../../domain/usecases/report_incident_usecase.dart';

enum ReportIncidentStatus { initial, equipmentLoading, equipmentLoaded, equipmentError, submitting, success, error }

class BreakdownReportProvider extends ChangeNotifier {
  final GetEquipmentInfoUseCase getEquipmentInfoUseCase;
  final ReportIncidentUseCase reportIncidentUseCase;

  BreakdownReportProvider({
    required this.getEquipmentInfoUseCase,
    required this.reportIncidentUseCase,
  });

  ReportIncidentStatus _status = ReportIncidentStatus.initial;
  ReportIncidentStatus get status => _status;

  String? _currentMachineId;
  String? get currentMachineId => _currentMachineId;

  String? _currentEquipmentUuid;
  String? get currentEquipmentUuid => _currentEquipmentUuid;

  String? _category;
  String? get category => _category;

  String? _family;
  String? get family => _family;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void _setStatus(ReportIncidentStatus status) {
    _status = status;
    notifyListeners();
  }

  Future<void> scanMachine(String machineId) async {
    _currentMachineId = machineId;
    _currentEquipmentUuid = null;
    _category = null;
    _family = null;
    _errorMessage = null;
    _setStatus(ReportIncidentStatus.equipmentLoading);

    try {
      final equipment = await getEquipmentInfoUseCase.execute(machineId);
      _currentEquipmentUuid = equipment.uuid;
      _category = equipment.category;
      _family = equipment.family;
      _setStatus(ReportIncidentStatus.equipmentLoaded);
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(ReportIncidentStatus.equipmentError);
    }
  }

  Future<void> submitReport() async {
    if (_currentEquipmentUuid == null) {
      _errorMessage = 'Vui lòng quét mã máy và đợi lấy thông tin thiết bị';
      _setStatus(ReportIncidentStatus.equipmentError);
      return;
    }

    _setStatus(ReportIncidentStatus.submitting);
    try {
      await reportIncidentUseCase.execute(_currentEquipmentUuid!);
      _setStatus(ReportIncidentStatus.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setStatus(ReportIncidentStatus.error);
    }
  }

  void reset() {
    _currentMachineId = null;
    _currentEquipmentUuid = null;
    _category = null;
    _family = null;
    _errorMessage = null;
    _setStatus(ReportIncidentStatus.initial);
  }
}
