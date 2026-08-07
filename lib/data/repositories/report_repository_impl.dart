import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart' hide Failure;
import '../../core/utils/result.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_remote_datasource.dart';
import '../models/production_report_request_dto.dart';
import '../models/report_history_dto.dart';
import '../models/check_barcode_response_dto.dart';

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDatasource remoteDatasource;

  ReportRepositoryImpl(this.remoteDatasource);

  @override
  Future<Result<CheckBarcodeResponseDto>> checkBarcode(
      String workOrderId, String cartonBarcode) async {
    try {
      final response =
          await remoteDatasource.checkBarcode(workOrderId, cartonBarcode);
      return Success(response);
    } on UnauthorizedException catch (e) {
      return Failure(UnauthorizedFailure(e.message).message);
    } on NetworkException catch (e) {
      return Failure(NetworkFailure(e.message).message);
    } on ServerException catch (e) {
      return Failure(ServerFailure(e.message).message);
    } catch (e) {
      return Failure(ServerFailure(e.toString()).message);
    }
  }

  @override
  Future<Result<bool>> submitReport(ProductionReportRequestDto request) async {
    try {
      final success = await remoteDatasource.submitReport(request);
      if (success) {
        return const Success(true);
      } else {
        return const Failure('Báo cáo thất bại do máy chủ từ chối.');
      }
    } on UnauthorizedException catch (e) {
      return Failure(UnauthorizedFailure(e.message).message);
    } on NetworkException catch (e) {
      return Failure(NetworkFailure(e.message).message);
    } on ServerException catch (e) {
      return Failure(ServerFailure(e.message).message);
    } catch (e) {
      return Failure(ServerFailure(e.toString()).message);
    }
  }

  @override
  Future<Result<List<ReportHistoryItem>>> getReportHistory({
    int page = 1, 
    int perPage = 50,
    String? search,
    String? reportDate,
    String? reportDateFrom,
    String? reportDateTo,
  }) async {
    try {
      final result = await remoteDatasource.getReportHistory(
        page: page, 
        perPage: perPage,
        search: search,
        reportDate: reportDate,
        reportDateFrom: reportDateFrom,
        reportDateTo: reportDateTo,
      );
      return Success(result);
    } on UnauthorizedException catch (e) {
      return Failure(UnauthorizedFailure(e.message).message);
    } on NetworkException catch (e) {
      return Failure(NetworkFailure(e.message).message);
    } on ServerException catch (e) {
      return Failure(ServerFailure(e.message).message);
    } catch (e) {
      return Failure(ServerFailure(e.toString()).message);
    }
  }
}
