import 'package:flutter/foundation.dart';
import '../../../../domain/usecases/get_report_history_usecase.dart';
import '../../../../data/models/report_history_dto.dart';
import '../../../../core/utils/result.dart';

class ReportHistoryProvider extends ChangeNotifier {
  final GetReportHistoryUseCase getReportHistoryUseCase;

  ReportHistoryProvider(this.getReportHistoryUseCase);

  final List<ReportHistoryItem> _items = [];
  List<ReportHistoryItem> get items => _items;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  int _currentPage = 1;
  bool _hasMoreData = true;
  bool get hasMoreData => _hasMoreData;

  final int _perPage = 50;

  String? _searchQuery;
  String? _reportDate;
  String? _reportDateFrom;
  String? _reportDateTo;

  void setSearchQuery(String? query) {
    _searchQuery = query;
  }

  void setDateFilters({String? date, String? dateFrom, String? dateTo}) {
    _reportDate = date;
    _reportDateFrom = dateFrom;
    _reportDateTo = dateTo;
  }

  Future<void> fetchReportHistory({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _items.clear();
      _hasMoreData = true;
      _errorMessage = null;
    }

    if (!_hasMoreData || _isLoading) return;

    _isLoading = true;
    notifyListeners();

    final result = await getReportHistoryUseCase(
      page: _currentPage,
      perPage: _perPage,
      search: _searchQuery,
      reportDate: _reportDate,
      reportDateFrom: _reportDateFrom,
      reportDateTo: _reportDateTo,
    );

    result.when(
      onSuccess: (data) {
        if (data.isEmpty) {
          _hasMoreData = false;
        } else {
          _items.addAll(data);
          _currentPage++;
          if (data.length < _perPage) {
            _hasMoreData = false;
          }
        }
        _errorMessage = null;
      },
      onFailure: (message) {
        _errorMessage = message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }
}
