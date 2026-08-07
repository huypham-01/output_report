import '../../core/errors/exceptions.dart';
import '../../core/network/api_client.dart';
import '../models/equipment_dto.dart';

abstract class EquipmentRemoteDatasource {
  Future<EquipmentDto> getEquipmentByMachineId(String machineId);
}

class EquipmentRemoteDatasourceImpl implements EquipmentRemoteDatasource {
  final ApiClient apiClient;

  EquipmentRemoteDatasourceImpl(this.apiClient);

  @override
  Future<EquipmentDto> getEquipmentByMachineId(String machineId) async {
    final response = await apiClient.get(
      'http://192.168.110.7/cmms/cip3/',
      queryParameters: {
        'c': 'EquipmentController',
        'm': 'getEquipmentByMachineId',
        'machine_id': machineId,
      },
    );

    if (response['status']?.toString() != 'success') {
      throw ServerException(
        response['message']?.toString() ?? 'Không lấy được thông tin thiết bị',
      );
    }

    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Dữ liệu thiết bị không hợp lệ');
    }

    return EquipmentDto.fromJson(data);
  }
}
