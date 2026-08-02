import '../../core/utils/result.dart';
import '../../data/models/production_report_request_dto.dart';
import '../../data/models/report_history_dto.dart';

abstract class ReportRepository {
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
