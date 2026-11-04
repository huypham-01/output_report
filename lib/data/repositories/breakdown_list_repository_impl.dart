import '../../domain/repositories/breakdown_list_repository.dart';
import '../datasources/breakdown_list_remote_datasource.dart';
import '../models/breakdown_list_dto.dart';

class BreakdownListRepositoryImpl implements BreakdownListRepository {
  final BreakdownListRemoteDatasource remoteDatasource;

  BreakdownListRepositoryImpl(this.remoteDatasource);

  @override
  Future<BreakdownListResponse> getAllReports({
    int page = 1,
    int limit = 20,
    String sortDir = 'desc',
  }) {
    return remoteDatasource.getAllReports(
      page: page,
      limit: limit,
      sortDir: sortDir,
    );
  }

  @override
  Future<BreakdownListResponse> getOnWaitReports({
    int page = 1,
    int limit = 50,
    String sortDir = 'desc',
  }) {
    return remoteDatasource.getOnWaitReports(
      page: page,
      limit: limit,
      sortDir: sortDir,
    );
  }
}
