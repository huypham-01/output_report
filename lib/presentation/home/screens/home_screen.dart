import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../auth/providers/login_provider.dart';
import '../../scanner/screens/scanner_screen.dart';

// ── Design Tokens (đồng bộ với breakdown_list & breakdown_report) ────────────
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

  static const cardShadow1 = Color(0x121565C0);
  static const cardShadow2 = Color(0x08000000);
}

/// ============================================================
/// MODEL: Thông tin người dùng
/// ============================================================
class UserInfo {
  final String fullName;
  final String username;
  final String employeeCode; // Mã nhân viên
  final String? avatarUrl;

  const UserInfo({
    required this.fullName,
    required this.username,
    required this.employeeCode,
    this.avatarUrl,
  });
}

/// ============================================================
/// HOME SCREEN
/// ============================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userEntity = context.watch<LoginProvider>().user;
    final currentUser = UserInfo(
      fullName: userEntity?.name ?? 'Unknown User',
      username:
          (userEntity?.username != null && userEntity!.username.isNotEmpty)
          ? userEntity.username
          : (userEntity?.id ?? ''),
      employeeCode: userEntity?.id ?? 'Unknown ID',
    );

    return Scaffold(
      backgroundColor: _C.background,
      drawer: HomeDrawer(
        user: currentUser,
        appVersion: '1.0.0 (2)',
        onLanguageTap: () => _showLanguagePicker(context),
        onLogoutTap: () => _confirmLogout(context),
      ),
      body: Stack(
        children: [
          // ── Gradient header background ────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 190,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_C.gradientStart, _C.gradientMid, _C.gradientEnd],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
            ),
          ),

          // ── Main Content ──────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header App Bar
                    _buildAppBar(context, currentUser),

                    // // Floating User Greeting Card
                    // Padding(
                    //   padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    //   child: _buildUserBanner(currentUser),
                    // ),

                    // Section title
                    // const Padding(
                    //   padding: EdgeInsets.fromLTRB(20, 8, 20, 10),
                    //   child: Row(
                    //     children: [
                    //       Icon(
                    //         Icons.grid_view_rounded,
                    //         size: 18,
                    //         color: _C.gradientStart,
                    //       ),
                    //       SizedBox(width: 8),
                    //       Text(
                    //         'Chức năng chính',
                    //         style: TextStyle(
                    //           fontSize: 16,
                    //           fontWeight: FontWeight.bold,
                    //           color: _C.onSurface,
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),

                    // Grid Menu
                    Expanded(
                      child: GridView.count(
                        crossAxisCount: 2,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.15,
                        children: [
                          _buildHomeCard(
                            context,
                            icon: Icons.assignment_add,
                            title: 'Báo cáo sản lượng',
                            subtitle: 'Nhập & gửi sản lượng ca',
                            color: const Color(0xFF1976D2),
                            onTap: () => context.push('/production-report'),
                          ),
                          _buildHomeCard(
                            context,
                            icon: Icons.qr_code_scanner_rounded,
                            title: 'Báo lỗi sự cố máy',
                            subtitle: 'Quét QR báo sự cố máy',
                            color: const Color(0xFFD32F2F),
                            onTap: () => _openBreakdownScanner(context),
                          ),
                          _buildHomeCard(
                            context,
                            icon: Icons.engineering_rounded,
                            title: 'Máy đang sự cố',
                            subtitle: 'Thiết bị chờ & đã sửa',
                            color: const Color(0xFFF57C00),
                            onTap: () => context.push('/report-breakdown'),
                          ),
                          _buildHomeCard(
                            context,
                            icon: Icons.verified_outlined,
                            title: 'Phản ánh chất lượng',
                            subtitle: 'Tính năng đang được phát triển',
                            color: const Color(0xFF7B1FA2),
                            onTap:() {},
                            // onTap: () => context.push('/quality-alert'),
                          ),
                          _buildHomeCard(
                            context,
                            icon: Icons.history_rounded,
                            title: 'Lịch sử báo cáo sản lượng',
                            subtitle: 'Tra cứu sản lượng đã gửi',
                            color: const Color(0xFF00897B),
                            onTap: () => context.push('/report-history'),
                          ),
                          _buildHomeCard(
                            context,
                            icon: Icons.check_circle_outline_rounded,
                            title: 'Sản lượng đã hoàn thành',
                            subtitle: 'Công đơn hoàn tất',
                            color: const Color(0xFF2E7D32),
                            onTap: () => context.push('/completed-production'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context, UserInfo user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Drawer menu button
          Builder(
            builder: (ctx) => GestureDetector(
              onTap: () => Scaffold.of(ctx).openDrawer(),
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
                  Icons.menu_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Title & Subtitle
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trang chủ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Hệ thống quản lý sản xuất',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          // Logout quick button
          // GestureDetector(
          //   onTap: () => _confirmLogout(context),
          //   child: Container(
          //     width: 42,
          //     height: 42,
          //     decoration: BoxDecoration(
          //       color: Colors.white.withValues(alpha: 0.2),
          //       shape: BoxShape.circle,
          //       border: Border.all(
          //         color: Colors.white.withValues(alpha: 0.4),
          //         width: 1.5,
          //       ),
          //     ),
          //     child: const Icon(
          //       Icons.logout_rounded,
          //       color: Colors.white,
          //       size: 20,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  // // ── User Banner Card ───────────────────────────────────────────────────────
  // Widget _buildUserBanner(UserInfo user) {
  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  //     decoration: BoxDecoration(
  //       color: _C.surface,
  //       borderRadius: BorderRadius.circular(18),
  //       boxShadow: const [
  //         BoxShadow(
  //           color: _C.cardShadow1,
  //           blurRadius: 14,
  //           offset: Offset(0, 4),
  //         ),
  //         BoxShadow(color: _C.cardShadow2, blurRadius: 4, offset: Offset(0, 1)),
  //       ],
  //     ),
  //     child: Row(
  //       children: [
  //         CircleAvatar(
  //           radius: 26,
  //           backgroundColor: _C.gradientStart.withValues(alpha: 0.1),
  //           backgroundImage: user.avatarUrl != null
  //               ? NetworkImage(user.avatarUrl!)
  //               : null,
  //           child: user.avatarUrl == null
  //               ? Text(
  //                   _getInitials(user.fullName),
  //                   style: const TextStyle(
  //                     fontSize: 18,
  //                     fontWeight: FontWeight.bold,
  //                     color: _C.gradientStart,
  //                   ),
  //                 )
  //               : null,
  //         ),
  //         const SizedBox(width: 14),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 user.fullName,
  //                 style: const TextStyle(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.bold,
  //                   color: _C.onSurface,
  //                 ),
  //                 maxLines: 1,
  //                 overflow: TextOverflow.ellipsis,
  //               ),
  //               const SizedBox(height: 3),
  //               Row(
  //                 children: [
  //                   Container(
  //                     padding: const EdgeInsets.symmetric(
  //                       horizontal: 8,
  //                       vertical: 2,
  //                     ),
  //                     decoration: BoxDecoration(
  //                       color: _C.gradientStart.withValues(alpha: 0.08),
  //                       borderRadius: BorderRadius.circular(6),
  //                     ),
  //                     child: Text(
  //                       'Mã NV: ${user.employeeCode}',
  //                       style: const TextStyle(
  //                         fontSize: 11.5,
  //                         fontWeight: FontWeight.w600,
  //                         color: _C.gradientStart,
  //                       ),
  //                     ),
  //                   ),
  //                   if (user.username.isNotEmpty &&
  //                       user.username != user.employeeCode) ...[
  //                     const SizedBox(width: 6),
  //                     Flexible(
  //                       child: Text(
  //                         '@${user.username}',
  //                         style: const TextStyle(
  //                           fontSize: 11.5,
  //                           color: _C.onSurfaceLight,
  //                         ),
  //                         overflow: TextOverflow.ellipsis,
  //                       ),
  //                     ),
  //                   ],
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //         Container(
  //           padding: const EdgeInsets.all(8),
  //           decoration: BoxDecoration(
  //             color: Colors.green.withValues(alpha: 0.1),
  //             shape: BoxShape.circle,
  //           ),
  //           child: const Icon(
  //             Icons.check_circle_rounded,
  //             color: Color(0xFF2E7D32),
  //             size: 20,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // ── Home Card ──────────────────────────────────────────────────────────────
  Widget _buildHomeCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(18),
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
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          splashColor: color.withValues(alpha: 0.1),
          highlightColor: color.withValues(alpha: 0.05),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 28, color: color),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _C.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: _C.onSurfaceMedium,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openBreakdownScanner(BuildContext context) async {
    final result = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const ScannerScreen()));

    if (!context.mounted || result == null || result.isEmpty) return;

    context.push('/brreakdown-report', extra: result);
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: _C.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _C.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Chọn ngôn ngữ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _C.onSurface,
                    ),
                  ),
                ),
                const Divider(height: 1, color: _C.divider),
                ListTile(
                  leading: const Text('🇻🇳', style: TextStyle(fontSize: 22)),
                  title: const Text('Tiếng Việt'),
                  trailing: const Icon(
                    Icons.check_circle_rounded,
                    color: _C.gradientStart,
                    size: 20,
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Text('🇬🇧', style: TextStyle(fontSize: 22)),
                  title: const Text('English'),
                  onTap: () {
                    Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFFD32F2F), size: 24),
            SizedBox(width: 8),
            Text(
              'Đăng xuất',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi tài khoản?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Hủy',
              style: TextStyle(color: _C.onSurfaceMedium),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<LoginProvider>().logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  static String _getInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

/// ============================================================
/// HOME DRAWER
/// ============================================================
class HomeDrawer extends StatelessWidget {
  final UserInfo user;
  final String appVersion;
  final VoidCallback onLanguageTap;
  final VoidCallback onLogoutTap;

  const HomeDrawer({
    super.key,
    required this.user,
    required this.appVersion,
    required this.onLanguageTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: _C.surface,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // ---------- HEADER: thông tin user ----------
            _buildUserHeader(context),

            // ---------- DANH SÁCH MENU ----------
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                children: [
                  _buildMenuItem(
                    icon: Icons.home_rounded,
                    label: 'Trang chủ',
                    isSelected: true,
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.assignment_add,
                    label: 'Báo cáo sản lượng',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/production-report');
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.history_rounded,
                    label: 'Lịch sử báo cáo sản lượng',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/report-history');
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.check_circle_outline_rounded,
                    label: 'Danh sách đã hoàn thành',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/completed-production');
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.engineering_rounded,
                    label: 'Máy đang gặp sự cố',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/report-breakdown');
                    },
                  ),
                  // _buildMenuItem(
                  //   icon: Icons.verified_outlined,
                  //   label: 'Phản ánh chất lượng',
                  //   onTap: () {
                  //     Navigator.pop(context);
                  //     context.push('/quality-alert');
                  //   },
                  // ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1, color: _C.divider),
                  ),
                  _buildMenuItem(
                    icon: Icons.logout_rounded,
                    label: 'Đăng xuất',
                    iconColor: const Color(0xFFD32F2F),
                    textColor: const Color(0xFFD32F2F),
                    onTap: () {
                      Navigator.pop(context);
                      onLogoutTap();
                    },
                  ),
                ],
              ),
            ),

            // ---------- FOOTER: version ----------
            _buildVersionFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_C.gradientStart, _C.gradientMid, _C.gradientEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.6),
                width: 2,
              ),
            ),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white,
              backgroundImage: user.avatarUrl != null
                  ? NetworkImage(user.avatarUrl!)
                  : null,
              child: user.avatarUrl == null
                  ? Text(
                      _HomeScreenState._getInitials(user.fullName),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _C.gradientStart,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.fullName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Mã NV: ${user.employeeCode}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (user.username.isNotEmpty &&
                  user.username != user.employeeCode) ...[
                const SizedBox(width: 6),
                Text(
                  '@${user.username}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
    bool isSelected = false,
  }) {
    final effectiveIconColor =
        iconColor ?? (isSelected ? _C.gradientStart : _C.onSurfaceMedium);
    final effectiveTextColor =
        textColor ?? (isSelected ? _C.gradientStart : _C.onSurface);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? _C.gradientStart.withValues(alpha: 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: effectiveIconColor, size: 22),
        title: Text(
          label,
          style: TextStyle(
            color: effectiveTextColor,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        onTap: onTap,
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }

  Widget _buildVersionFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _C.divider)),
      ),
      child: Column(
        children: [
          Text(
            'Phiên bản $appVersion',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _C.onSurfaceLight,
            ),
          ),
        ],
      ),
    );
  }
}
