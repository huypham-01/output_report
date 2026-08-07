import '../../core/utils/result.dart';
import '../../data/models/check_barcode_response_dto.dart';
import '../repositories/report_repository.dart';

class CheckBarcodeUseCase {
  final ReportRepository repository;

  CheckBarcodeUseCase(this.repository);

  Future<Result<CheckBarcodeResponseDto>> call(
      String workOrderId, String cartonBarcode) {
    return repository.checkBarcode(workOrderId, cartonBarcode);
  }
}
