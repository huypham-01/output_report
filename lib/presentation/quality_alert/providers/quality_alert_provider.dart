import 'package:flutter/foundation.dart';
import '../../../data/models/quality_alert_dto.dart';
import '../../../data/models/quality_alert_submit_dto.dart';
import '../../../domain/usecases/get_quality_alerts_usecase.dart';
import '../../../domain/usecases/submit_quality_alert_usecase.dart';

enum QualityAlertStatus { initial, loading, loaded, error }

class QualityAlertProvider extends ChangeNotifier {
  final GetQualityAlertsUseCase getQualityAlertsUseCase;
  final SubmitQualityAlertUseCase submitQualityAlertUseCase;

  QualityAlertProvider(
    this.getQualityAlertsUseCase,
    this.submitQualityAlertUseCase,
  );

  QualityAlertStatus _status = QualityAlertStatus.initial;
  QualityAlertStatus get status => _status;

  final List<QualityAlertItem> _items = [];
  List<QualityAlertItem> get items => _filteredItems;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;
  int get total => _total;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String _selectedStatusFilter = 'all'; // 'all', 'issued', 'in_progress', 'resolved'
  String get selectedStatusFilter => _selectedStatusFilter;

  // ── Submit State ───────────────────────────────────────────────────────────
  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  String? _submitError;
  String? get submitError => _submitError;

  void clearSubmitError() {
    _submitError = null;
    notifyListeners();
  }

  // ── Search & Filter ────────────────────────────────────────────────────────
  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void setStatusFilter(String filter) {
    _selectedStatusFilter = filter;
    notifyListeners();
  }

  List<QualityAlertItem> get _filteredItems {
    return _items.where((item) {
      // 1. Status Filter
      if (_selectedStatusFilter != 'all') {
        if (_selectedStatusFilter == 'issued' &&
            item.status.toLowerCase() != 'issued') {
          return false;
        }
        if (_selectedStatusFilter == 'in_progress' &&
            item.status.toLowerCase() != 'in_progress' &&
            item.status.toLowerCase() != 'handling') {
          return false;
        }
        if (_selectedStatusFilter == 'resolved' &&
            item.status.toLowerCase() != 'resolved' &&
            item.status.toLowerCase() != 'closed') {
          return false;
        }
      }

      // 2. Search query filter
      if (_searchQuery.isEmpty) return true;

      final matchCode = item.code.toLowerCase().contains(_searchQuery);
      final matchProduct = (item.product ?? '').toLowerCase().contains(_searchQuery);
      final matchEquipment = (item.equipment ?? '').toLowerCase().contains(_searchQuery);
      final matchProblem = (item.problem ?? '').toLowerCase().contains(_searchQuery);
      final matchReporter = (item.reporter ?? '').toLowerCase().contains(_searchQuery);
      final matchInspectionCode =
          (item.inspection?.code ?? '').toLowerCase().contains(_searchQuery);

      return matchCode ||
          matchProduct ||
          matchEquipment ||
          matchProblem ||
          matchReporter ||
          matchInspectionCode;
    }).toList();
  }

  // ── Fetching Data ──────────────────────────────────────────────────────────
  Future<void> fetchQualityAlerts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _items.clear();
      _hasMore = true;
      _errorMessage = null;
      _status = QualityAlertStatus.loading;
      notifyListeners();
    } else {
      if (!_hasMore || _isLoadingMore) return;
      _isLoadingMore = true;
      notifyListeners();
    }

    try {
      final response = await getQualityAlertsUseCase(page: _currentPage);

      if (response.success) {
        if (refresh) {
          _items.clear();
        }
        _items.addAll(response.data);

        if (response.meta != null) {
          _currentPage = response.meta!.currentPage + 1;
          _lastPage = response.meta!.lastPage;
          _total = response.meta!.total;
          _hasMore = response.meta!.currentPage < _lastPage;
        } else {
          _hasMore = response.data.isNotEmpty;
          if (_hasMore) _currentPage++;
        }

        _status = QualityAlertStatus.loaded;
        _errorMessage = null;
      } else {
        _status = QualityAlertStatus.error;
        _errorMessage = 'Không thể tải danh sách phản ánh chất lượng';
      }
    } catch (e) {
      _status = QualityAlertStatus.error;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // ── Submit Handling ────────────────────────────────────────────────────────
  Future<bool> submitQualityAlert(QualityAlertSubmitRequest request) async {
    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    try {
      final success = await submitQualityAlertUseCase(request);
      if (success) {
        await fetchQualityAlerts(refresh: true);
        return true;
      } else {
        _submitError = 'Gửi phản ánh chất lượng thất bại';
        return false;
      }
    } catch (e) {
      _submitError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
