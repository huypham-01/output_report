import '../../data/models/breakdown_list_dto.dart';
import '../repositories/breakdown_list_repository.dart';

class GetAllBreakdownReportsUseCase {
  final BreakdownListRepository repository;

  GetAllBreakdownReportsUseCase(this.repository);

  Future<BreakdownListResponse> call({
    int page = 1,
    int limit = 20,
    String sortDir = 'desc',
  }) {
    return repository.getAllReports(
      page: page,
      limit: limit,
      sortDir: sortDir,
    );
  }
}
