import '../../data/models/breakdown_list_dto.dart';
import '../repositories/breakdown_list_repository.dart';

class GetOnWaitBreakdownReportsUseCase {
  final BreakdownListRepository repository;

  GetOnWaitBreakdownReportsUseCase(this.repository);

  Future<BreakdownListResponse> call({
    int page = 1,
    int limit = 50,
    String sortDir = 'desc',
  }) {
    return repository.getOnWaitReports(
      page: page,
      limit: limit,
      sortDir: sortDir,
    );
  }
}
