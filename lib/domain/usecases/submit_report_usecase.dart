import '../../core/utils/result.dart';
import '../../data/models/production_report_request_dto.dart';
import '../repositories/report_repository.dart';

class SubmitReportUseCase {
  final ReportRepository repository;

  SubmitReportUseCase(this.repository);

  Future<Result<bool>> call(ProductionReportRequestDto request) async {
    return await repository.submitReport(request);
  }
}
