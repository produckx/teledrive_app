import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Account info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tài khoản', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF0088CC),
                      child: Text(
                        (user?['email']?.toString() ?? 'T').substring(0, 1).toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      user?['full_name']?.toString().trim().isNotEmpty == true
                          ? user!['full_name'].toString().trim()
                          : user?['email']?.toString() ?? 'Tài khoản',
                    ),
                    subtitle: Text(user?['email']?.toString() ?? ''),
                    trailing: user?['is_superuser'] == true
                        ? const Chip(label: Text('Admin', style: TextStyle(fontSize: 11)))
                        : null,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Theme settings
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Giao diện', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('Hệ thống')),
                      ButtonSegment(value: ThemeMode.light, label: Text('Sáng')),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Tối')),
                    ],
                    selected: {theme.themeMode},
                    onSelectionChanged: (set) => theme.setThemeMode(set.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Admin: reconnect Telegram
          if (auth.isSuperuser && !auth.tgConnected) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.telegram, color: Color(0xFF0088CC)),
                title: const Text('Kết nối tài khoản Telegram'),
                subtitle: const Text(
                  'Admin cần kết nối một lần để chia sẻ session với mọi người dùng.',
                  style: TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, '/tg-connect'),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Logout
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Đăng xuất?'),
                    content: const Text('Bạn sẽ đăng xuất khỏi phiên làm việc hiện tại.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: Colors.red),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Đăng xuất'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await auth.logout();
                  if (mounted) Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
          ),
          const SizedBox(height: 24),

          // App Info
          Center(
            child: Text(
              '${AppConstants.appName} v${AppConstants.appVersion}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}