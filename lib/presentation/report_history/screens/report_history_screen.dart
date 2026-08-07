import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../data/models/report_history_dto.dart';
import '../providers/report_history_provider.dart';

// ── Design Tokens (đồng bộ với production_report_screen) ─────────────────────
class _AppColors {
  static const primary = Color(0xFF1A73E8);
  static const primaryLight = Color(0xFFE8F0FE);
  static const accent = Color(0xFF34A853);
  static const accentLight = Color(0xFFE6F4EA);
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF1F3F4);
  static const onSurface = Color(0xFF202124);
  static const onSurfaceMedium = Color(0xFF5F6368);
  static const onSurfaceLight = Color(0xFF9AA0A6);
  static const divider = Color(0xFFE8EAED);
  static const cardShadow = Color(0x0D000000);
}

// ── Main Screen ───────────────────────────────────────────────────────────────
class ReportHistoryScreen extends StatefulWidget {
  const ReportHistoryScreen({super.key});

  @override
  State<ReportHistoryScreen> createState() => _ReportHistoryScreenState();
}

class _ReportHistoryScreenState extends State<ReportHistoryScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  // Bộ lọc đang active
  String? _activeReportDate;
  String? _activeReportDateFrom;
  String? _activeReportDateTo;

  bool _initialized = false;
  bool _wasActive = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
      _initialized = true;
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        context.read<ReportHistoryProvider>().fetchReportHistory();
      }
    });

    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchCtrl.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _loadData() {
    final provider = context.read<ReportHistoryProvider>();
    provider.setSearchQuery(
      _searchCtrl.text.isNotEmpty ? _searchCtrl.text : null,
    );
    provider.setDateFilters(
      date: _activeReportDate,
      dateFrom: _activeReportDateFrom,
      dateTo: _activeReportDateTo,
    );
    provider.fetchReportHistory(refresh: true);
  }

  bool get _hasActiveFilter =>
      _activeReportDate != null ||
      _activeReportDateFrom != null ||
      _activeReportDateTo != null;

  String get _activeFilterLabel {
    if (_activeReportDate != null) return _activeReportDate!;
    if (_activeReportDateFrom != null && _activeReportDateTo != null) {
      return '$_activeReportDateFrom → $_activeReportDateTo';
    }
    return '';
  }

  Future<void> _showFilterSheet() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: _AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: _AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Lọc theo ngày',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _AppColors.onSurface,
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: _AppColors.divider),
                  const SizedBox(height: 4),
                  _FilterOption(
                    icon: Icons.calendar_today_outlined,
                    iconColor: _AppColors.primary,
                    title: 'Ngày cụ thể',
                    subtitle: 'Chọn một ngày duy nhất',
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) {
                        final dateStr =
                            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                        if (!mounted) return;
                        setState(() {
                          _activeReportDate = dateStr;
                          _activeReportDateFrom = null;
                          _activeReportDateTo = null;
                        });
                        _loadData();
                      }
                    },
                  ),
                  _FilterOption(
                    icon: Icons.date_range_outlined,
                    iconColor: const Color(0xFF9C27B0),
                    title: 'Khoảng ngày',
                    subtitle: 'Chọn từ ngày đến ngày',
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      final range = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: _AppColors.primary,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (range != null) {
                        final fromStr =
                            '${range.start.year}-${range.start.month.toString().padLeft(2, '0')}-${range.start.day.toString().padLeft(2, '0')}';
                        final toStr =
                            '${range.end.year}-${range.end.month.toString().padLeft(2, '0')}-${range.end.day.toString().padLeft(2, '0')}';
                        if (!mounted) return;
                        setState(() {
                          _activeReportDate = null;
                          _activeReportDateFrom = fromStr;
                          _activeReportDateTo = toStr;
                        });
                        _loadData();
                      }
                    },
                  ),
                  if (_hasActiveFilter)
                    _FilterOption(
                      icon: Icons.clear_all_outlined,
                      iconColor: const Color(0xFFEA4335),
                      title: 'Xoá bộ lọc ngày',
                      subtitle: 'Hiển thị tất cả lịch sử',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        setState(() {
                          _activeReportDate = null;
                          _activeReportDateFrom = null;
                          _activeReportDateTo = null;
                        });
                        _loadData();
                      },
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;
      if (isCurrent && !_wasActive) {
        if (_initialized) {
          setState(() {
            _activeReportDate = null;
            _activeReportDateFrom = null;
            _activeReportDateTo = null;
          });
          _searchCtrl.clear();
          _loadData();
        }
        _wasActive = true;
      } else if (!isCurrent) {
        _wasActive = false;
      }
    });

    return Scaffold(
      backgroundColor: _AppColors.background,
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            if (_hasActiveFilter || _searchCtrl.text.isNotEmpty)
              _buildActiveFilterBar(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: _AppColors.divider, height: 1),
      ),
      title: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              textAlignVertical: TextAlignVertical.center,
              decoration: const InputDecoration(
                hintText: 'Tìm kiếm lịch sử báo cáo...',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintStyle: TextStyle(
                  color: _AppColors.onSurfaceLight,
                  fontSize: 15,
                ),
              ),
              style: const TextStyle(color: _AppColors.onSurface, fontSize: 15),
              onSubmitted: (_) => _loadData(),
            ),
          ),
        ],
      ),
      actions: [
        if (_searchCtrl.text.isNotEmpty)
          IconButton(
            icon: const Icon(
              Icons.close,
              color: _AppColors.onSurfaceMedium,
              size: 20,
            ),
            onPressed: () {
              _searchCtrl.clear();
              _loadData();
            },
          )
        else
          IconButton(
            icon: const Icon(Icons.search, color: _AppColors.onSurfaceMedium),
            onPressed: _loadData,
          ),
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: Icon(
                Icons.filter_alt_outlined,
                color: _hasActiveFilter
                    ? _AppColors.primary
                    : _AppColors.onSurfaceMedium,
              ),
              onPressed: _showFilterSheet,
            ),
            if (_hasActiveFilter)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: _AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildActiveFilterBar() {
    final parts = <String>[];
    if (_searchCtrl.text.isNotEmpty) parts.add('Tìm: "${_searchCtrl.text}"');
    if (_hasActiveFilter) parts.add('Ngày: $_activeFilterLabel');
    final label = parts.join('  ·  ');

    return Container(
      width: double.infinity,
      color: _AppColors.primaryLight,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 14, color: _AppColors.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: _AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _activeReportDate = null;
                _activeReportDateFrom = null;
                _activeReportDateTo = null;
              });
              _searchCtrl.clear();
              _loadData();
            },
            child: const Text(
              'Xoá tất cả',
              style: TextStyle(
                fontSize: 12,
                color: _AppColors.primary,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<ReportHistoryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.items.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: _AppColors.primary),
          );
        }

        if (provider.errorMessage != null && provider.items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE8E6),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: const Icon(
                      Icons.error_outline,
                      color: Color(0xFFEA4335),
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _AppColors.onSurfaceMedium,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => provider.fetchReportHistory(refresh: true),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Thử lại'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (provider.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _AppColors.background,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: const Icon(
                    Icons.inbox_outlined,
                    color: _AppColors.onSurfaceLight,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Không có dữ liệu',
                  style: TextStyle(
                    color: _AppColors.onSurfaceMedium,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        // Build groups
        final groups = <String, List<ReportHistoryItem>>{};
        for (final it in provider.items) {
          final key = (it.workOrderId ?? 'N/A').toString();
          groups.putIfAbsent(key, () => []).add(it);
        }
        final keys = groups.keys.toList();

        return RefreshIndicator(
          color: _AppColors.primary,
          onRefresh: () => provider.fetchReportHistory(refresh: true),
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            itemCount: keys.length + (provider.hasMoreData ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == keys.length) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(color: _AppColors.primary),
                  ),
                );
              }

              final groupKey = keys[index];
              final groupItems = groups[groupKey]!;
              return _GroupCard(groupItems: groupItems);
            },
          ),
        );
      },
    );
  }
}

// ── Group Card ────────────────────────────────────────────────────────────────
class _GroupCard extends StatefulWidget {
  final List<ReportHistoryItem> groupItems;

  const _GroupCard({required this.groupItems});

  @override
  State<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<_GroupCard>
    with SingleTickerProviderStateMixin {
  // default collapsed
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final groupItems = widget.groupItems;
    final first = groupItems.first;
    final totalReported = groupItems.fold<int>(
      0,
      (s, it) => s + (it.reportedQuantity ?? 0),
    );
    final orderQty = first.orderQuantityCtn ?? 0;
    final progress = orderQty > 0
        ? (totalReported / orderQty).clamp(0.0, 1.0)
        : 0.0;
    final isComplete = totalReported >= orderQty && orderQty > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: _AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card Header (tap to expand/collapse)──────────────────────────
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isComplete
                          ? _AppColors.accentLight
                          : _AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isComplete
                          ? Icons.check_circle_outline
                          : Icons.assignment_outlined,
                      color: isComplete
                          ? _AppColors.accent
                          : _AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          first.workOrder ?? 'N/A',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: _AppColors.onSurface,
                            letterSpacing: -0.2,
                          ),
                        ),
                        if (first.demandWk != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            first.demandWk!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _AppColors.onSurfaceMedium,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${groupItems.length} lần báo',
                      style: const TextStyle(
                        fontSize: 11,
                        color: _AppColors.onSurfaceMedium,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // expand/collapse icon
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: _AppColors.onSurfaceMedium,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          // ── Progress Section ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Hoàn thành',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _AppColors.onSurfaceMedium,
                      ),
                    ),
                    Text(
                      '${NumberFormatter.format(totalReported.toString())} / ${NumberFormatter.format(orderQty.toString())} thùng',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isComplete
                            ? _AppColors.accent
                            : _AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: _AppColors.background,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isComplete ? _AppColors.accent : _AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _AppColors.divider),
          // ── Individual Report Items (collapsible) ──────────────────────────
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: groupItems
                  .map((item) => _ReportItemTile(item: item))
                  .toList(),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
            firstCurve: Curves.easeInOut,
            secondCurve: Curves.easeInOut,
          ),
        ],
      ),
    );
  }
}

// ── Report Item Tile ─────────────────────────────────────────────────────────
class _ReportItemTile extends StatelessWidget {
  final ReportHistoryItem item;

  const _ReportItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.person_outline,
              color: _AppColors.onSurfaceMedium,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.fullName ?? item.employeeCode ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: _AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_outlined,
                      size: 11,
                      color: _AppColors.onSurfaceLight,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      item.reportDate ?? 'N/A',
                      style: const TextStyle(
                        fontSize: 11,
                        color: _AppColors.onSurfaceMedium,
                      ),
                    ),
                    if (item.employeeCode != null) ...[
                      const SizedBox(width: 8),
                      const Text(
                        '·',
                        style: TextStyle(color: _AppColors.onSurfaceLight),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.employeeCode!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: _AppColors.onSurfaceMedium,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                NumberFormatter.format(item.reportedQuantity.toString()),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _AppColors.primary,
                ),
              ),
              Text(
                'thùng',
                style: const TextStyle(
                  fontSize: 11,
                  color: _AppColors.onSurfaceLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Filter Option Tile ────────────────────────────────────────────────────────
class _FilterOption extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _FilterOption({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _AppColors.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _AppColors.onSurfaceMedium,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: _AppColors.onSurfaceLight,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
