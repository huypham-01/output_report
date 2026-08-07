import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/number_formatter.dart';
import '../../../domain/entities/work_order_entity.dart';
import '../../production_report/providers/work_order_provider.dart';

// ── Design Tokens (đồng bộ với design system chung) ──────────────────────────
class _AppColors {
  static const primary = Color(0xFF1A73E8);
  static const accent = Color(0xFF34A853);
  static const accentLight = Color(0xFFE6F4EA);
  static const danger = Color(0xFFEA4335);
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF1F3F4);
  static const onSurface = Color(0xFF202124);
  static const onSurfaceMedium = Color(0xFF5F6368);
  static const onSurfaceLight = Color(0xFF9AA0A6);
  static const divider = Color(0xFFE8EAED);
  static const cardShadow = Color(0x0D000000);
}

// ── Main Screen ───────────────────────────────────────────────────────────────
class CompletedProductionScreen extends StatefulWidget {
  const CompletedProductionScreen({super.key});

  @override
  State<CompletedProductionScreen> createState() =>
      _CompletedProductionScreenState();
}

class _CompletedProductionScreenState extends State<CompletedProductionScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();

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
    });

    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _loadData() {
    context.read<WorkOrderProvider>().loadWorkOrders(
      status: 'close',
      search: _searchCtrl.text.isNotEmpty ? _searchCtrl.text : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AppColors.background,
      appBar: _buildAppBar(),
      body: FadeTransition(opacity: _fadeAnimation, child: _buildBody()),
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
      title: TextField(
        controller: _searchCtrl,
        textAlignVertical: TextAlignVertical.center,
        decoration: const InputDecoration(
          hintText: 'Tìm kiếm công đơn hoàn thành...',
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          hintStyle: TextStyle(color: _AppColors.onSurfaceLight, fontSize: 15),
        ),
        style: const TextStyle(color: _AppColors.onSurface, fontSize: 15),
        onSubmitted: (_) => _loadData(),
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
      ],
    );
  }

  Widget _buildBody() {
    return Consumer<WorkOrderProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.workOrders.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: _AppColors.primary),
          );
        }

        if (provider.hasError && provider.workOrders.isEmpty) {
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
                      color: _AppColors.danger,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage ?? 'Lỗi khi tải dữ liệu',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _AppColors.onSurfaceMedium,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _loadData,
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

        if (provider.workOrders.isEmpty) {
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
                  'Không có công đơn hoàn thành',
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

        return RefreshIndicator(
          color: _AppColors.primary,
          onRefresh: () async => _loadData(),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            itemCount: provider.workOrders.length,
            itemBuilder: (context, index) {
              return _WorkOrderCard(wo: provider.workOrders[index]);
            },
          ),
        );
      },
    );
  }
}

// ── Work Order Card ───────────────────────────────────────────────────────────
class _WorkOrderCard extends StatelessWidget {
  final WorkOrderEntity wo;

  const _WorkOrderCard({required this.wo});

  @override
  Widget build(BuildContext context) {
    final isHit = wo.hitMiss == 'HIT';
    final isMiss = wo.hitMiss == 'MISS';

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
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
          // ── Card Header ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wo.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _AppColors.onSurface,
                    letterSpacing: -0.2,
                  ),
                ),
                // if (wo.hitMiss != null)
                //   Container(
                //     padding: const EdgeInsets.symmetric(
                //       horizontal: 8,
                //       vertical: 4,
                //     ),
                //     decoration: BoxDecoration(
                //       color: isHit
                //           ? _AppColors.accentLight
                //           : isMiss
                //           ? const Color(0xFFFCE8E6)
                //           : _AppColors.background,
                //       borderRadius: BorderRadius.circular(20),
                //     ),
                //     child: Text(
                //       wo.hitMiss!,
                //       style: TextStyle(
                //         fontSize: 11,
                //         fontWeight: FontWeight.w700,
                //         color: isHit
                //             ? _AppColors.accent
                //             : isMiss
                //             ? _AppColors.danger
                //             : _AppColors.onSurfaceMedium,
                //       ),
                //     ),
                //   ),
              ],
            ),
          ),

          const Divider(height: 1, color: _AppColors.divider),

          // ── Stats Row ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _StatChip(
                  icon: Icons.inventory_2_outlined,
                  label: 'Đặt hàng',
                  value: NumberFormatter.format(wo.orderQuantityCtn.toString()),
                  color: _AppColors.primary,
                ),
                const SizedBox(width: 8),
                _StatChip(
                  icon: Icons.check_rounded,
                  label: 'Hoàn thành',
                  value: NumberFormatter.format(wo.completedCtn.toString()),
                  color: _AppColors.accent,
                ),
                const SizedBox(width: 8),
                _StatChip(
                  icon: Icons.check_rounded,
                  label: 'Cây',
                  value: NumberFormatter.format(wo.completedPcs.toString()),
                  color: _AppColors.accent,
                ),
                const SizedBox(width: 8),

                if (wo.completedDate != null) ...[
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(
                        Icons.event_available_outlined,
                        size: 12,
                        color: _AppColors.onSurfaceLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        wo.completedDate!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: _AppColors.onSurfaceMedium,
                        ),
                      ),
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
}

// ── Stat Chip ─────────────────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: _AppColors.onSurfaceLight,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
