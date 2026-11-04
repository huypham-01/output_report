import '../../data/models/breakdown_list_dto.dart';

abstract class BreakdownListRepository {
  Future<BreakdownListResponse> getAllReports({
    int page = 1,
    int limit = 20,
    String sortDir = 'desc',
  });

  Future<BreakdownListResponse> getOnWaitReports({
    int page = 1,
    int limit = 50,
    String sortDir = 'desc',
  });
}
