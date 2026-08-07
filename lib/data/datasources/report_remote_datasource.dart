import '../../core/network/api_client.dart';
import '../models/production_report_request_dto.dart';
import '../models/report_history_dto.dart';
import '../models/check_barcode_response_dto.dart';
abstract class ReportRemoteDatasource {
  Future<CheckBarcodeResponseDto> checkBarcode(
      String workOrderId, String cartonBarcode);
  Future<bool> submitReport(ProductionReportRequestDto request);
  Future<List<ReportHistoryItem>> getReportHistory({
    int page = 1, 
    int perPage = 50,
    String? search,
    String? reportDate,
    String? reportDateFrom,
    String? reportDateTo,
  });
}

class ReportRemoteDatasourceImpl implements ReportRemoteDatasource {
  final ApiClient apiClient;

  ReportRemoteDatasourceImpl(this.apiClient);

  @override
  Future<CheckBarcodeResponseDto> checkBarcode(
      String workOrderId, String cartonBarcode) async {
    final response = await apiClient.post(
      '?c=Report&m=checkBarcode&work_order_id=$workOrderId&carton_barcode=$cartonBarcode',
    );
    return CheckBarcodeResponseDto.fromJson(response);
  }

  @override
  Future<bool> submitReport(ProductionReportRequestDto request) async {
    final response = await apiClient.post(
      '?c=Report&m=store',
      data: request.toJson(),
    );
    
    if (response.containsKey('success')) {
      return response['success'] == true;
    }
    
    // Nếu backend không trả về success flag một cách rõ ràng nhưng HTTP status 200
    return true;
  }

  @override
  Future<List<ReportHistoryItem>> getReportHistory({
    int page = 1, 
    int perPage = 50,
    String? search,
    String? reportDate,
    String? reportDateFrom,
    String? reportDateTo,
  }) async {
    final Map<String, dynamic> queryParameters = {
      'page': page,
      'per_page': perPage,
    };
    if (search != null && search.isNotEmpty) queryParameters['search'] = search;
    if (reportDate != null && reportDate.isNotEmpty) queryParameters['report_date'] = reportDate;
    if (reportDateFrom != null && reportDateFrom.isNotEmpty) queryParameters['report_date_from'] = reportDateFrom;
    if (reportDateTo != null && reportDateTo.isNotEmpty) queryParameters['report_date_to'] = reportDateTo;

    final response = await apiClient.get(
      '?c=Report&m=index',
      queryParameters: queryParameters,
    );
    
    final result = ReportHistoryResponse.fromJson(response);
    return result.data;
  }
}
