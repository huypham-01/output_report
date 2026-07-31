import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../auth/providers/login_provider.dart';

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

class _HomeScreenState extends State<HomeScreen> {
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
      appBar: AppBar(title: const Text('Trang chủ')),
      drawer: HomeDrawer(
        user: currentUser,
        appVersion: '1.0.0', // TODO: lấy động qua package_info_plus nếu muốn
        onLanguageTap: () => _showLanguagePicker(context),
        onLogoutTap: () => _confirmLogout(context),
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          _buildHomeCard(
            context,
            icon: Icons.assignment_add,
            title: 'Báo cáo sản lượng',
            color: Colors.blue,
            onTap: () => context.push('/production-report'),
          ),
          _buildHomeCard(
            context,
            icon: Icons.history,
            title: 'Lịch sử báo cáo',
            color: Colors.orange,
            onTap: () => context.push('/report-history'),
          ),
          _buildHomeCard(
            context,
            icon: Icons.check_circle_outline,
            title: 'DS đã hoàn thành',
            color: Colors.green,
            onTap: () => context.push('/completed-production'),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Chọn ngôn ngữ',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              ListTile(
                leading: const Text('🇻🇳'),
                title: const Text('Tiếng Việt'),
                onTap: () {
                  // TODO: đổi locale ứng dụng ở đây
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Text('🇬🇧'),
                title: const Text('English'),
                onTap: () {
                  // TODO: đổi locale ứng dụng ở đây
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // đóng dialog
              // TODO: gọi logic đăng xuất thật (clear token, điều hướng về Login...)
              // Navigator.of(context).pushAndRemoveUntil(
              //   MaterialPageRoute(builder: (_) => const LoginScreen()),
              //   (route) => false,
              // );
            },
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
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
      child: SafeArea(
        child: Column(
          children: [
            // ---------- HEADER: thông tin user ----------
            _buildUserHeader(context),

            // ---------- DANH SÁCH MENU ----------
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildMenuItem(
                    icon: Icons.home_outlined,
                    label: 'Trang chủ',
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.person_outline,
                    label: 'Thông tin cá nhân',
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: điều hướng đến màn hình hồ sơ
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    label: 'Cài đặt',
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: điều hướng đến màn hình cài đặt
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.notifications_outlined,
                    label: 'Thông báo',
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: điều hướng đến màn hình thông báo
                    },
                  ),
                  const Divider(),
                  _buildMenuItem(
                    icon: Icons.language_outlined,
                    label: 'Ngôn ngữ',
                    onTap: onLanguageTap,
                  ),
                  _buildMenuItem(
                    icon: Icons.help_outline,
                    label: 'Trợ giúp',
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: điều hướng đến màn hình trợ giúp
                    },
                  ),
                  const Divider(),
                  _buildMenuItem(
                    icon: Icons.logout,
                    label: 'Đăng xuất',
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: onLogoutTap,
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
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white,
            backgroundImage: user.avatarUrl != null
                ? NetworkImage(user.avatarUrl!)
                : null,
            child: user.avatarUrl == null
                ? Text(
                    _getInitials(user.fullName),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            user.fullName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '@${user.username}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Mã NV: ${user.employeeCode}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
            ),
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
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(label, style: TextStyle(color: textColor)),
      onTap: onTap,
    );
  }

  Widget _buildVersionFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Text(
        'Phiên bản $appVersion',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
    );
  }

  String _getInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
