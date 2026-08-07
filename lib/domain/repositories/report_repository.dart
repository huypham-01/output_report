import '../../core/utils/result.dart';
import '../../data/models/production_report_request_dto.dart';
import '../../data/models/report_history_dto.dart';
import '../../data/models/check_barcode_response_dto.dart';

abstract class ReportRepository {
  Future<Result<CheckBarcodeResponseDto>> checkBarcode(
      String workOrderId, String cartonBarcode);
  Future<Result<bool>> submitReport(ProductionReportRequestDto request);
  Future<Result<List<ReportHistoryItem>>> getReportHistory({
    int page = 1, 
    int perPage = 50,
    String? search,
    String? reportDate,
    String? reportDateFrom,
    String? reportDateTo,
  });
}
