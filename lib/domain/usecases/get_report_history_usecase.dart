import '../../core/utils/result.dart';
import '../../data/models/report_history_dto.dart';
import '../repositories/report_repository.dart';

class GetReportHistoryUseCase {
  final ReportRepository repository;

  GetReportHistoryUseCase(this.repository);

  Future<Result<List<ReportHistoryItem>>> call({
    int page = 1, 
    int perPage = 50,
    String? search,
    String? reportDate,
    String? reportDateFrom,
    String? reportDateTo,
  }) {
    return repository.getReportHistory(
      page: page, 
      perPage: perPage,
      search: search,
      reportDate: reportDate,
      reportDateFrom: reportDateFrom,
      reportDateTo: reportDateTo,
    );
  }
}
