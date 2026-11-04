import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/models/quality_alert_dto.dart';
import '../providers/quality_alert_provider.dart';
import 'quality_alert_submit_screen.dart';

// ── Design Tokens (consistent with breakdown_list & home_screen) ─────────────
class _C {
  static const gradientStart = Color(0xFF1565C0);
  static const gradientMid = Color(0xFF1976D2);
  static const gradientEnd = Color(0xFF42A5F5);
  static const background = Color(0xFFF4F6FB);
  static const surface = Colors.white;
  static const onSurface = Color(0xFF1A1A2E);
  static const onSurfaceMedium = Color(0xFF5F6368);
  static const onSurfaceLight = Color(0xFF9AA0A6);
  static const divider = Color(0xFFE8EAED);

  // Status colors
  static const alertRed = Color(0xFFD32F2F);
  static const alertRedLight = Color(0xFFFFEBEE);
  static const alertOrange = Color(0xFFE65100);
  static const alertOrangeLight = Color(0xFFFFF3E0);
  static const alertGreen = Color(0xFF2E7D32);
  static const alertGreenLight = Color(0xFFE8F5E9);
  static const alertPurple = Color(0xFF7B1FA2);
  static const alertPurpleLight = Color(0xFFF3E5F5);

  static const cardShadow1 = Color(0x121565C0);
  static const cardShadow2 = Color(0x08000000);
}

class QualityAlertScreen extends StatefulWidget {
  const QualityAlertScreen({super.key});

  @override
  State<QualityAlertScreen> createState() => _QualityAlertScreenState();
}

class _QualityAlertScreenState extends State<QualityAlertScreen>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _searchController = TextEditingController();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _fadeController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QualityAlertProvider>().fetchQualityAlerts(refresh: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      context.read<QualityAlertProvider>().fetchQualityAlerts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QualityAlertProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: _C.background,
          body: Stack(
            children: [
              // ── Gradient Header ───────────────────────────────────────────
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

              // ── Main Content ─────────────────────────────────────────────
              SafeArea(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAppBar(context, provider),
                        _buildSearchBar(provider),
                        const SizedBox(height: 8),
                        _buildFilterChips(provider),
                        const SizedBox(height: 8),
                        Expanded(child: _buildBody(provider)),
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

  // ── AppBar ─────────────────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context, QualityAlertProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          // Title
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quality Alerts',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'IPQC quality alerts & incidents',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          // Refresh button
          GestureDetector(
            onTap: () => provider.fetchQualityAlerts(refresh: true),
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
              child: provider.status == QualityAlertStatus.loading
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

  // ── Search Bar ─────────────────────────────────────────────────────────────
  Widget _buildSearchBar(QualityAlertProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: _C.cardShadow1,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: provider.setSearchQuery,
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            hintText: 'Search by alert ID, machine, product, defect...',
            hintStyle: const TextStyle(fontSize: 13, color: _C.onSurfaceLight),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: _C.gradientStart,
              size: 22,
            ),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      provider.setSearchQuery('');
                    },
                  )
                : null,
            border: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        ),
      ),
    );
  }

  // ── Filter Chips ───────────────────────────────────────────────────────────
  Widget _buildFilterChips(QualityAlertProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildChip(
            label: 'All',
            count: provider.status == QualityAlertStatus.loaded
                ? provider.items.length
                : null,
            isSelected: provider.selectedStatusFilter == 'all',
            onTap: () => provider.setStatusFilter('all'),
          ),
          const SizedBox(width: 8),
          _buildChip(
            label: 'New',
            isSelected: provider.selectedStatusFilter == 'issued',
            onTap: () => provider.setStatusFilter('issued'),
          ),
          const SizedBox(width: 8),
          // _buildChip(
          //   label: 'In progress',
          //   isSelected: provider.selectedStatusFilter == 'in_progress',
          //   onTap: () => provider.setStatusFilter('in_progress'),
          // ),
          // const SizedBox(width: 8),
          _buildChip(
            label: 'Resolved',
            isSelected: provider.selectedStatusFilter == 'resolved',
            onTap: () => provider.setStatusFilter('resolved'),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    int? count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? _C.gradientStart : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _C.gradientStart : _C.divider,
            width: 1,
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: _C.cardShadow1,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : _C.onSurfaceMedium,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.25)
                      : _C.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : _C.onSurfaceMedium,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Body ───────────────────────────────────────────────────────────────────
  Widget _buildBody(QualityAlertProvider provider) {
    if (provider.status == QualityAlertStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.status == QualityAlertStatus.error && provider.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _C.alertRedLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: _C.alertRed,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                provider.errorMessage ?? 'Failed to load the list',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: _C.onSurfaceMedium),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => provider.fetchQualityAlerts(refresh: true),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _C.gradientStart,
                  foregroundColor: Colors.white,
                  elevation: 0,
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
      return RefreshIndicator(
        onRefresh: () => provider.fetchQualityAlerts(refresh: true),
        color: _C.gradientStart,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.15),
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: _C.cardShadow1,
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.verified_outlined,
                      color: _C.onSurfaceLight,
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No quality reports',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _C.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'No incident alerts reported by IPQC',
                    style: TextStyle(fontSize: 12.5, color: _C.onSurfaceMedium),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchQualityAlerts(refresh: true),
      color: _C.gradientStart,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: provider.items.length + (provider.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= provider.items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final item = provider.items[index];
          return _QualityAlertCard(
            item: item,
            onTap: () => _openSubmitScreen(context, item),
            onLongPress: () => _showDetailBottomSheet(context, item),
          );
        },
      ),
    );
  }

  void _openSubmitScreen(BuildContext context, QualityAlertItem item) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => QualityAlertSubmitScreen(alertItem: item),
      ),
    );

    if (result == true && mounted) {
      this.context.read<QualityAlertProvider>().fetchQualityAlerts(
        refresh: true,
      );
    }
  }

  // ── Detail Bottom Sheet ────────────────────────────────────────────────────
  void _showDetailBottomSheet(BuildContext context, QualityAlertItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _C.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.code,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: _C.gradientStart,
                            ),
                          ),
                          Text(
                            item.displayProduct,
                            style: const TextStyle(
                              fontSize: 13,
                              color: _C.onSurfaceMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusBadge(item),
                  ],
                ),
              ),
              const Divider(height: 1, color: _C.divider),
              // Content
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Problem box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _C.alertRedLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _C.alertRed.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: _C.alertRed,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Issue / Incident detected:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: _C.alertRed,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.displayProblem,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _C.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Information section
                    const Text(
                      'Details',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: _C.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildDetailRow(
                      'Equipment (Machine)',
                      item.displayEquipment,
                    ),
                    _buildDetailRow(
                      'Department / Workshop',
                      item.department ?? 'Unknown',
                    ),
                    _buildDetailRow('Disposition', item.dispositionLabel),
                    _buildDetailRow(
                      'Recurring',
                      item.recurring ? 'Yes (Repeated)' : 'No',
                    ),
                    if (item.reinspection != null &&
                        item.reinspection!.isNotEmpty)
                      _buildDetailRow('Reinspection', item.reinspectionLabel),
                    _buildDetailRow('Reporter', item.reporter ?? 'Unknown'),
                    _buildDetailRow(
                      'Detected at',
                      item.detectedAt ?? item.createdAt ?? 'Unknown',
                    ),

                    // Inspection info
                    if (item.inspection != null) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Inspection details (IPQC)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _C.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildDetailRow('Inspection ID', item.inspection!.code),
                      _buildDetailRow(
                        'Result',
                        item.inspection!.result ?? 'Unknown',
                      ),
                      _buildDetailRow(
                        'Sample size',
                        item.inspection!.sampleSize?.toString() ?? 'Unknown',
                      ),
                      if (item.inspection!.counts != null) ...[
                        _buildDetailRow(
                          'Critical defects',
                          item.inspection!.counts!.critical.toString(),
                        ),
                        _buildDetailRow(
                          'Major defects',
                          item.inspection!.counts!.major.toString(),
                        ),
                        _buildDetailRow(
                          'Minor defects',
                          item.inspection!.counts!.minor.toString(),
                        ),
                      ],
                    ],

                    // Defect stats
                    if (item.defectStats.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Detected defects',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _C.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...item.defectStats.map((defect) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _C.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _C.divider),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: defect.severity == 'Critical'
                                      ? _C.alertRedLight
                                      : (defect.severity == 'Major'
                                            ? _C.alertOrangeLight
                                            : _C.alertGreenLight),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  defect.severity ?? 'Defect',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: defect.severity == 'Critical'
                                        ? _C.alertRed
                                        : (defect.severity == 'Major'
                                              ? _C.alertOrange
                                              : _C.alertGreen),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      defect.displayName,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _C.onSurface,
                                      ),
                                    ),
                                    if (defect.code != null)
                                      Text(
                                        'Defect ID: ${defect.code}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: _C.onSurfaceMedium,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (defect.pieces != null)
                                Text(
                                  '${defect.pieces} pcs',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: _C.gradientStart,
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: _C.onSurfaceMedium),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: _C.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(QualityAlertItem item) {
    Color bg = _C.alertOrangeLight;
    Color text = _C.alertOrange;

    final s = item.status.toLowerCase();
    if (s == 'issued') {
      bg = _C.alertRedLight;
      text = _C.alertRed;
    } else if (s == 'resolved' || s == 'closed') {
      bg = _C.alertGreenLight;
      text = _C.alertGreen;
    } else if (s == 'in_progress') {
      bg = _C.gradientStart.withValues(alpha: 0.1);
      text = _C.gradientStart;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        item.statusLabel,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: text,
        ),
      ),
    );
  }
}

// ── Quality Alert Card ────────────────────────────────────────────────────────
class _QualityAlertCard extends StatelessWidget {
  final QualityAlertItem item;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _QualityAlertCard({
    required this.item,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: _C.cardShadow1,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
          BoxShadow(color: _C.cardShadow2, blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Code + Status + Disposition
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _C.gradientStart.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.code,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _C.gradientStart,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (item.disposition != null &&
                        item.disposition!.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _C.alertPurpleLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.dispositionLabel,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: _C.alertPurple,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    // _buildStatusChip(item),
                  ],
                ),
                const SizedBox(height: 10),

                // Product & Equipment
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.displayProduct,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _C.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _C.background,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _C.divider),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.precision_manufacturing_rounded,
                            size: 13,
                            color: _C.onSurfaceMedium,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.displayEquipment,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: _C.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Problem Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _C.alertRedLight.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _C.alertRed.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: _C.alertRed,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.displayProblem,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: _C.alertRed,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                // Defect Chips (if available)
                // if (item.defectStats.isNotEmpty) ...[
                //   const SizedBox(height: 8),
                //   Wrap(
                //     spacing: 6,
                //     runSpacing: 4,
                //     children: item.defectStats.take(3).map((d) {
                //       return Container(
                //         padding: const EdgeInsets.symmetric(
                //           horizontal: 7,
                //           vertical: 2,
                //         ),
                //         decoration: BoxDecoration(
                //           color: _C.background,
                //           borderRadius: BorderRadius.circular(6),
                //         ),
                //         child: Text(
                //           '${d.displayName} (${d.pieces ?? 1} pcs)',
                //           style: const TextStyle(
                //             fontSize: 10.5,
                //             color: _C.onSurfaceMedium,
                //           ),
                //         ),
                //       );
                //     }).toList(),
                //   ),
                // ],

                // const SizedBox(height: 10),
                // const Divider(height: 1, color: _C.divider),
                const SizedBox(height: 8),

                // Footer: Reporter and Date
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 14,
                      color: _C.onSurfaceLight,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.reporter ?? 'Unknown reporter',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: _C.onSurfaceMedium,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item.detectedAt != null || item.createdAt != null) ...[
                      const Icon(
                        Icons.access_time_rounded,
                        size: 13,
                        color: _C.onSurfaceLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.detectedAt ?? item.createdAt ?? '',
                        style: const TextStyle(
                          fontSize: 11,
                          color: _C.onSurfaceLight,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),

                // Action Bar: "Handle report"
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: _C.gradientStart.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.edit_note_rounded,
                        color: _C.gradientStart,
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Tap to handle this report',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: _C.gradientStart,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: _C.gradientStart,
                        size: 12,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(QualityAlertItem item) {
    Color bg = _C.alertOrangeLight;
    Color text = _C.alertOrange;

    final s = item.status.toLowerCase();
    if (s == 'issued') {
      bg = _C.alertRedLight;
      text = _C.alertRed;
    } else if (s == 'resolved' || s == 'closed') {
      bg = _C.alertGreenLight;
      text = _C.alertGreen;
    } else if (s == 'in_progress') {
      bg = _C.gradientStart.withValues(alpha: 0.1);
      text = _C.gradientStart;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        item.statusLabel,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }
}
