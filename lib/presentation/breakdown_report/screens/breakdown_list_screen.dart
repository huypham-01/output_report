import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models/breakdown_list_dto.dart';
import '../providers/breakdown_list_provider.dart';

// ── Design Tokens (đồng bộ với breakdown_report_screen) ──────────────────────
class _C {
  static const gradientStart = Color(0xFF1565C0);
  static const gradientMid = Color(0xFF1976D2);
  static const gradientEnd = Color(0xFF42A5F5);
  static const background = Color(0xFFF4F6FB);
  static const surface = Colors.white;
  static const onSurface = Color(0xFF1A1A2E);
  static const onSurfaceMedium = Color(0xFF5F6368);
  static const onSurfaceLight = Color(0xFF9AA0A6);

  // Tab pending – màu đỏ/cam
  static const pending = Color(0xFFD32F2F);
  static const pendingLight = Color(0xFFFFEBEE);
  static const pendingAccent = Color(0xFFFF5252);

  // Tab repaired – màu xanh lá
  static const repaired = Color(0xFF2E7D32);
  static const repairedLight = Color(0xFFE8F5E9);
  static const repairedAccent = Color(0xFF43A047);

  static const cardShadow1 = Color(0x121565C0);
  static const cardShadow2 = Color(0x08000000);
}

// ── Main Screen ───────────────────────────────────────────────────────────────
class BreakdownListScreen extends StatefulWidget {
  const BreakdownListScreen({super.key});

  @override
  State<BreakdownListScreen> createState() => _BreakdownListScreenState();
}

class _BreakdownListScreenState extends State<BreakdownListScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _pendingScrollCtrl;
  late ScrollController _repairedScrollCtrl;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this, initialIndex: 0);

    _pendingScrollCtrl = ScrollController()..addListener(_onPendingScroll);
    _repairedScrollCtrl = ScrollController()..addListener(_onRepairedScroll);

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BreakdownListProvider>().fetchReports(refresh: true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pendingScrollCtrl.dispose();
    _repairedScrollCtrl.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _onPendingScroll() {
    if (_pendingScrollCtrl.position.pixels >=
        _pendingScrollCtrl.position.maxScrollExtent - 80) {
      context.read<BreakdownListProvider>().fetchPendingReports();
    }
  }

  void _onRepairedScroll() {
    if (_repairedScrollCtrl.position.pixels >=
        _repairedScrollCtrl.position.maxScrollExtent - 80) {
      context.read<BreakdownListProvider>().fetchRepairedReports();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BreakdownListProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: _C.background,
          body: Stack(
            children: [
              // ── Gradient header background ──────────────────────────────────
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 200,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _C.gradientStart,
                        _C.gradientMid,
                        _C.gradientEnd,
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(36),
                      bottomRight: Radius.circular(36),
                    ),
                  ),
                ),
              ),

              // ── Content ────────────────────────────────────────────────────
              SafeArea(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAppBar(context, provider),
                        // _buildStatBadges(provider),
                        // const SizedBox(height: 12),
                        _buildTabBar(),
                        const SizedBox(height: 4),
                        Expanded(child: _buildTabBarView(provider)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // AppBar
  // ────────────────────────────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context, BreakdownListProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Máy đang gặp sự cố',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Danh sách báo cáo sự cố thiết bị',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          // Refresh button
          GestureDetector(
            onTap: () {
              if (_tabController.index == 0) {
                context
                    .read<BreakdownListProvider>()
                    .fetchPendingReports(refresh: true);
              } else {
                context
                    .read<BreakdownListProvider>()
                    .fetchRepairedReports(refresh: true);
              }
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: provider.status == BreakdownListStatus.loading
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Stat badges
  // ────────────────────────────────────────────────────────────────────────────
  Widget _buildStatBadges(BreakdownListProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _StatBadge(
            label: 'Đang chờ',
            count: provider.pendingItems.length,
            color: _C.pendingAccent,
            icon: Icons.warning_amber_rounded,
          ),
          const SizedBox(width: 12),
          _StatBadge(
            label: 'Đã sửa',
            count: provider.repairedItems.length,
            color: _C.repairedAccent,
            icon: Icons.check_circle_outline_rounded,
          ),
          const SizedBox(width: 12),
          _StatBadge(
            label: 'Tổng cộng',
            count: provider.allItems.length,
            color: _C.gradientEnd,
            icon: Icons.list_alt_rounded,
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // TabBar
  // ────────────────────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: _C.cardShadow1,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_C.gradientStart, _C.gradientMid],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelColor: Colors.white,
          unselectedLabelColor: _C.onSurfaceMedium,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13.5,
          ),
          padding: const EdgeInsets.all(4),
          tabs: const [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 18),
                  SizedBox(width: 6),
                  Text('Đang chờ sửa'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.build_circle_outlined, size: 18),
                  SizedBox(width: 6),
                  Text('Đã sửa chữa'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // TabBarView
  // ────────────────────────────────────────────────────────────────────────────
  Widget _buildTabBarView(BreakdownListProvider provider) {
    return TabBarView(
      controller: _tabController,
      children: [
        _BreakdownTabContent(
          status: provider.pendingStatus,
          items: provider.pendingItems,
          errorMessage: provider.pendingErrorMessage,
          scrollController: _pendingScrollCtrl,
          hasMoreData: provider.hasMorePending,
          isLoadingMore: provider.isLoadingMorePending,
          isPendingTab: true,
          onRefresh: () => context
              .read<BreakdownListProvider>()
              .fetchPendingReports(refresh: true),
        ),
        _BreakdownTabContent(
          status: provider.repairedStatus,
          items: provider.repairedItems,
          errorMessage: provider.repairedErrorMessage,
          scrollController: _repairedScrollCtrl,
          hasMoreData: provider.hasMoreRepaired,
          isLoadingMore: provider.isLoadingMoreRepaired,
          isPendingTab: false,
          onRefresh: () => context
              .read<BreakdownListProvider>()
              .fetchRepairedReports(refresh: true),
        ),
      ],
    );
  }
}

// ── Stat Badge ────────────────────────────────────────────────────────────────
class _StatBadge extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _StatBadge({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tab Content ───────────────────────────────────────────────────────────────
class _BreakdownTabContent extends StatelessWidget {
  final BreakdownListStatus status;
  final List<BreakdownListItem> items;
  final String? errorMessage;
  final ScrollController scrollController;
  final bool hasMoreData;
  final bool isLoadingMore;
  final bool isPendingTab;
  final VoidCallback onRefresh;

  const _BreakdownTabContent({
    required this.status,
    required this.items,
    required this.errorMessage,
    required this.scrollController,
    required this.hasMoreData,
    required this.isLoadingMore,
    required this.isPendingTab,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    // Initial loading
    if (status == BreakdownListStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error (with empty list)
    if (status == BreakdownListStatus.error && items.isEmpty) {
      return _ErrorView(message: errorMessage, onRetry: onRefresh);
    }

    // Empty state
    if (status == BreakdownListStatus.loaded && items.isEmpty) {
      return _EmptyView(isPending: isPendingTab);
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: _C.gradientStart,
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: items.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _BreakdownCard(item: items[index], isPendingTab: isPendingTab);
        },
      ),
    );
  }
}

// ── Breakdown Card ────────────────────────────────────────────────────────────
class _BreakdownCard extends StatelessWidget {
  final BreakdownListItem item;
  final bool isPendingTab;

  const _BreakdownCard({required this.item, required this.isPendingTab});

  Color get _accentColor => isPendingTab ? _C.pending : _C.repaired;
  Color get _accentLight => isPendingTab ? _C.pendingLight : _C.repairedLight;

  @override
  Widget build(BuildContext context) {
    if (isPendingTab) {
      return _buildPendingCard(context);
    }
    return _buildRepairedCard(context);
  }

  // ── Tab Đang chờ sửa: Tối ưu nhỏ gọn, hiển thị được nhiều dòng nhất ────────
  Widget _buildPendingCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accentColor.withValues(alpha: 0.18)),
        boxShadow: const [
          BoxShadow(color: _C.cardShadow1, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Dòng 1: Icon máy + Mã máy + Phân loại (family/category) + Ca + Chip Chờ sửa
          Row(
            children: [
              Text(
                item.displayMachineName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _accentColor,
                ),
              ),
              if (item.family != null || item.category != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    [
                      if (item.family != null && item.family!.isNotEmpty)
                        item.family!,
                      if (item.category != null && item.category!.isNotEmpty)
                        item.category!,
                    ].join(' • '),
                    style: const TextStyle(
                      fontSize: 12,
                      color: _C.onSurfaceMedium,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ] else
                const Spacer(),
              if (item.shift != null && item.shift!.isNotEmpty) ...[
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _accentLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.shift == 'day'
                        ? 'Ca ngày'
                        : (item.shift == 'night' ? 'Ca đêm' : item.shift!),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: _accentColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          // Dòng 2: Người gửi và Thời gian báo cáo bố trí nhỏ gọn trên 1 dòng
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 13,
                color: _C.onSurfaceLight,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item.displayReporter,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: _C.onSurfaceMedium,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (item.createdAt != null) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.access_time_rounded,
                  size: 13,
                  color: _C.onSurfaceLight,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatDateTime(item.createdAt!),
                  style: const TextStyle(
                    fontSize: 11,
                    color: _C.onSurfaceLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
          if (item.description != null && item.description!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 32),
              child: Text(
                item.description!,
                style: const TextStyle(
                  fontSize: 11,
                  color: _C.onSurfaceMedium,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Tab Đã sửa chữa ────────────────────────────────────────────────────────
  Widget _buildRepairedCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: _C.cardShadow1,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
          BoxShadow(color: _C.cardShadow2, blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: _accentLight,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: _accentColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.build_circle_rounded,
                    color: _accentColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.displayMachineName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _accentColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (item.family != null || item.category != null)
                        Text(
                          [
                            if (item.family != null && item.family!.isNotEmpty)
                              item.family!,
                            if (item.category != null &&
                                item.category!.isNotEmpty)
                              item.category!,
                          ].join(' • '),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: _accentColor.withValues(alpha: 0.8),
                          ),
                        ),
                    ],
                  ),
                ),
                if (item.shift != null && item.shift!.isNotEmpty) ...[
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _accentColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      item.shift == 'day'
                          ? 'Ca ngày'
                          : (item.shift == 'night' ? 'Ca đêm' : item.shift!),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: _accentColor,
                      ),
                    ),
                  ),
                ],
                _StatusChip(
                  label: 'Đã sửa',
                  color: _accentColor,
                  bgColor: _accentColor.withValues(alpha: 0.12),
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.error_outline_rounded,
                  label: 'Sự cố máy',
                  value: item.displayIssue,
                  maxLines: 2,
                ),
                if (item.displayMethod != null) ...[
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.build_rounded,
                    label: 'Cách khắc phục',
                    value: item.displayMethod!,
                    valueColor: _C.repaired,
                    maxLines: 2,
                  ),
                ],
                const Divider(height: 12, color: Color(0xFFEEEEEE)),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 13,
                            color: _C.onSurfaceLight,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.displayReporter,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: _C.onSurfaceMedium,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.createdAt != null) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.access_time_rounded,
                        size: 13,
                        color: _C.onSurfaceLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDateTime(item.createdAt!),
                        style: const TextStyle(
                          fontSize: 11,
                          color: _C.onSurfaceLight,
                        ),
                      ),
                    ],
                  ],
                ),
                if (item.displayFixer != null || item.fixedAt != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (item.displayFixer != null) ...[
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.engineering_outlined,
                                size: 13,
                                color: _C.repaired,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  item.displayFixer!,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: _C.repaired,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (item.fixedAt != null) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 13,
                          color: _C.repaired,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDateTime(item.fixedAt!),
                          style: const TextStyle(
                            fontSize: 11,
                            color: _C.repaired,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(String raw) {
    try {
      final dt = DateTime.parse(raw);
      final date =
          '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
      final time =
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      return '$date $time';
    } catch (_) {
      return raw;
    }
  }
}

// ── Info Row ──────────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final int maxLines;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.maxLines = 1,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: maxLines > 1
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: _C.onSurfaceLight),
        const SizedBox(width: 8),
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: _C.onSurfaceLight),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? _C.onSurface,
            ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ── Status Chip ───────────────────────────────────────────────────────────────
class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;

  const _StatusChip({
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

// ── Empty View ────────────────────────────────────────────────────────────────
class _EmptyView extends StatelessWidget {
  final bool isPending;
  const _EmptyView({required this.isPending});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: (isPending ? _C.pendingLight : _C.repairedLight),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPending
                  ? Icons.check_circle_outline_rounded
                  : Icons.build_circle_outlined,
              size: 56,
              color: isPending ? _C.pending : _C.repaired,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isPending ? 'Không có máy chờ sửa!' : 'Chưa có máy nào được sửa',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _C.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isPending
                ? 'Tất cả thiết bị đang hoạt động bình thường'
                : 'Danh sách sửa chữa hoàn thành sẽ hiển thị tại đây',
            style: const TextStyle(fontSize: 13, color: _C.onSurfaceLight),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Error View ────────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _ErrorView({this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                shape: BoxShape.circle,
                border: Border.all(
                  color: _C.pending.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 48,
                color: _C.pending,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Không thể tải dữ liệu',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _C.onSurface,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: const TextStyle(fontSize: 13, color: _C.onSurfaceLight),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _C.gradientStart,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
