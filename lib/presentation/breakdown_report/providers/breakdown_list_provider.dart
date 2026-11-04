import 'package:flutter/foundation.dart';
import '../../../data/models/breakdown_list_dto.dart';
import '../../../domain/usecases/get_all_breakdown_reports_usecase.dart';
import '../../../domain/usecases/get_on_wait_breakdown_reports_usecase.dart';

enum BreakdownListStatus { initial, loading, loaded, error }

class BreakdownListProvider extends ChangeNotifier {
  final GetAllBreakdownReportsUseCase getAllBreakdownReportsUseCase;
  final GetOnWaitBreakdownReportsUseCase getOnWaitBreakdownReportsUseCase;

  BreakdownListProvider(
    this.getAllBreakdownReportsUseCase,
    this.getOnWaitBreakdownReportsUseCase,
  );

  // ─── Pending (Đang chờ sửa) State ──────────────────────────────────────────
  BreakdownListStatus _pendingStatus = BreakdownListStatus.initial;
  BreakdownListStatus get pendingStatus => _pendingStatus;

  final List<BreakdownListItem> _pendingItems = [];
  List<BreakdownListItem> get pendingItems => _pendingItems;

  String? _pendingErrorMessage;
  String? get pendingErrorMessage => _pendingErrorMessage;

  bool _isLoadingMorePending = false;
  bool get isLoadingMorePending => _isLoadingMorePending;

  bool _hasMorePending = true;
  bool get hasMorePending => _hasMorePending;

  int _pendingPage = 1;
  static const int _pendingLimit = 50;

  // ─── Repaired (Đã sửa) State ───────────────────────────────────────────────
  BreakdownListStatus _repairedStatus = BreakdownListStatus.initial;
  BreakdownListStatus get repairedStatus => _repairedStatus;

  final List<BreakdownListItem> _repairedItems = [];
  List<BreakdownListItem> get repairedItems => _repairedItems;

  String? _repairedErrorMessage;
  String? get repairedErrorMessage => _repairedErrorMessage;

  bool _isLoadingMoreRepaired = false;
  bool get isLoadingMoreRepaired => _isLoadingMoreRepaired;

  bool _hasMoreRepaired = true;
  bool get hasMoreRepaired => _hasMoreRepaired;

  int _repairedPage = 1;
  static const int _repairedLimit = 50;

  // ─── Combined / Compatibility Getters ──────────────────────────────────────
  BreakdownListStatus get status {
    if (_pendingStatus == BreakdownListStatus.loading ||
        _repairedStatus == BreakdownListStatus.loading) {
      return BreakdownListStatus.loading;
    }
    if (_pendingStatus == BreakdownListStatus.error &&
        _pendingItems.isEmpty &&
        _repairedItems.isEmpty) {
      return BreakdownListStatus.error;
    }
    if (_pendingStatus == BreakdownListStatus.loaded ||
        _repairedStatus == BreakdownListStatus.loaded) {
      return BreakdownListStatus.loaded;
    }
    return BreakdownListStatus.initial;
  }

  List<BreakdownListItem> get allItems => [
        ..._pendingItems,
        ..._repairedItems,
      ];

  String? get errorMessage => _pendingErrorMessage ?? _repairedErrorMessage;

  bool get isLoadingMore => _isLoadingMorePending || _isLoadingMoreRepaired;

  bool get hasMoreData => _hasMorePending || _hasMoreRepaired;

  // ─── Actions ─────────────────────────────────────────────────────────────────

  /// Fetch danh sách đang chờ sửa chữa từ api BreakdownController&m=getOnWaitReports
  Future<void> fetchPendingReports({bool refresh = false}) async {
    if (refresh) {
      _pendingPage = 1;
      _pendingItems.clear();
      _hasMorePending = true;
      _pendingErrorMessage = null;
      _pendingStatus = BreakdownListStatus.loading;
      notifyListeners();
    } else {
      if (!_hasMorePending || _isLoadingMorePending) return;
      _isLoadingMorePending = true;
      notifyListeners();
    }

    try {
      final response = await getOnWaitBreakdownReportsUseCase(
        page: _pendingPage,
        limit: _pendingLimit,
        sortDir: 'desc',
      );

      if (response.data.isEmpty) {
        _hasMorePending = false;
      } else {
        _pendingItems.addAll(response.data);
        _pendingPage++;
        if (response.totalPages != null && _pendingPage > response.totalPages!) {
          _hasMorePending = false;
        } else if (response.total != null &&
            _pendingItems.length >= response.total!) {
          _hasMorePending = false;
        } else if (response.data.length < _pendingLimit) {
          _hasMorePending = false;
        }
      }

      _pendingStatus = BreakdownListStatus.loaded;
      _pendingErrorMessage = null;
    } catch (e) {
      _pendingErrorMessage = e.toString();
      if (_pendingStatus != BreakdownListStatus.loaded) {
        _pendingStatus = BreakdownListStatus.error;
      }
    } finally {
      _isLoadingMorePending = false;
      notifyListeners();
    }
  }

  /// Fetch danh sách đã sửa chữa
  Future<void> fetchRepairedReports({bool refresh = false}) async {
    if (refresh) {
      _repairedPage = 1;
      _repairedItems.clear();
      _hasMoreRepaired = true;
      _repairedErrorMessage = null;
      _repairedStatus = BreakdownListStatus.loading;
      notifyListeners();
    } else {
      if (!_hasMoreRepaired || _isLoadingMoreRepaired) return;
      _isLoadingMoreRepaired = true;
      notifyListeners();
    }

    try {
      final response = await getAllBreakdownReportsUseCase(
        page: _repairedPage,
        limit: _repairedLimit,
        sortDir: 'desc',
      );

      final repaired = response.data.where((e) => e.isRepaired).toList();

      if (response.data.isEmpty) {
        _hasMoreRepaired = false;
      } else {
        _repairedItems.addAll(repaired);
        _repairedPage++;
        if (response.totalPages != null &&
            _repairedPage > response.totalPages!) {
          _hasMoreRepaired = false;
        } else if (response.total != null &&
            _repairedItems.length >= response.total!) {
          _hasMoreRepaired = false;
        } else if (response.data.length < _repairedLimit) {
          _hasMoreRepaired = false;
        }
      }

      _repairedStatus = BreakdownListStatus.loaded;
      _repairedErrorMessage = null;
    } catch (e) {
      _repairedErrorMessage = e.toString();
      if (_repairedStatus != BreakdownListStatus.loaded) {
        _repairedStatus = BreakdownListStatus.error;
      }
    } finally {
      _isLoadingMoreRepaired = false;
      notifyListeners();
    }
  }

  /// Fetch cả 2 tab
  Future<void> fetchReports({bool refresh = false}) async {
    await Future.wait([
      fetchPendingReports(refresh: refresh),
      fetchRepairedReports(refresh: refresh),
    ]);
  }
}
