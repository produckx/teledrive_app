import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/files_provider.dart';
import '../providers/folders_provider.dart';
import '../providers/storage_provider.dart';
import '../providers/download_provider.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/file_card.dart';
import '../widgets/upload_dialog.dart';
import 'files_screen.dart';
import 'folders_screen.dart';
import 'storage_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    DashboardTab(),
    FilesScreen(),
    FoldersScreen(),
    StorageScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final foldersProvider = context.read<FoldersProvider>();
    final filesProvider = context.read<FilesProvider>();
    final storageProvider = context.read<StorageProvider>();

    await Future.wait([
      foldersProvider.loadFolders(),
      filesProvider.loadFiles(refresh: true),
      storageProvider.loadStorageData(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    final downloadProvider = context.watch<DownloadProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => setState(() => _selectedIndex = index),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: Text('Dashboard'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.folder_outlined),
                  selectedIcon: Icon(Icons.folder),
                  label: Text('Files'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.folder_special_outlined),
                  selectedIcon: Icon(Icons.folder_special),
                  label: Text('Folders'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.storage_outlined),
                  selectedIcon: Icon(Icons.storage),
                  label: Text('Storage'),
                ),
              ],
            ),
          if (isWide) const VerticalDivider(width: 1),
          Expanded(child: _screens[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: !isWide
          ? NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
                NavigationDestination(icon: Icon(Icons.folder_outlined), selectedIcon: Icon(Icons.folder), label: 'Files'),
                NavigationDestination(icon: Icon(Icons.folder_special_outlined), selectedIcon: Icon(Icons.folder_special), label: 'Folders'),
                NavigationDestination(icon: Icon(Icons.storage_outlined), selectedIcon: Icon(Icons.storage), label: 'Storage'),
              ],
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Stack(
        children: [
          if (downloadProvider.hasActiveDownload)
            Positioned(
              bottom: 80,
              right: 0,
              child: FloatingActionButton(
                backgroundColor: Colors.blue,
                mini: true,
                child: const Icon(Icons.download, color: Colors.white, size: 20),
                onPressed: () => _showDownloadManager(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: FloatingActionButton.extended(
              onPressed: () => _showUploadDialog(),
              icon: const Icon(Icons.upload),
              label: const Text('Tải lên'),
            ),
          ),
        ],
      ),
    );
  }

  void _showUploadDialog() {
    showDialog(
      context: context,
      builder: (context) => const UploadDialog(),
    );
  }

  void _showDownloadManager() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'File đang tải',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Consumer<DownloadProvider>(
                  builder: (context, provider, child) {
                    if (provider.activeDownloads.isEmpty) {
                      return const Center(
                        child: Text('Không có file đang tải'),
                      );
                    }
                    return ListView.builder(
                      controller: scrollController,
                      itemCount: provider.activeDownloads.length,
                      itemBuilder: (context, index) {
                        final download = provider.activeDownloads[index];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.download, color: Colors.blue),
                            title: Text(download.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: LinearProgressIndicator(value: download.progress),
                            trailing: Text('${(download.progress * 100).toStringAsFixed(0)}%'),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardTab extends StatelessWidget {
  const DashboardTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Consumer3<StorageProvider, FilesProvider, FoldersProvider>(
      builder: (context, storage, files, folders, child) {
        final stats = storage.stats;

        return RefreshIndicator(
          onRefresh: () async {
            await storage.loadStorageData();
            await files.loadFiles(refresh: true);
            await folders.loadFolders();
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF0088CC),
                    child: Text(
                      (auth.user?['full_name']?.toString().isNotEmpty == true
                              ? auth.user!['full_name'].toString()[0]
                              : 'T')
                          .toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    (auth.user?['full_name']?.toString() ?? '').trim().isEmpty
                        ? 'Tài khoản của tôi'
                        : auth.user!['full_name'].toString().trim(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    auth.user?['email']?.toString() ?? '',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: auth.isSuperuser
                      ? Icon(Icons.check_circle,
                          color: auth.tgConnected ? Colors.green : Colors.grey,
                          size: 16)
                      : const Chip(
                          label: Text('Người dùng', style: TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        ),
                ),
              ),
              if (auth.isSuperuser && !auth.tgConnected) ...[
                const SizedBox(height: 12),
                Card(
                  color: Colors.orange.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber, color: Colors.orange),
                    title: const Text('Chưa kết nối Telegram', style: TextStyle(fontSize: 13)),
                    subtitle: const Text(
                      'Admin cần kết nối tài khoản Telegram một lần để chia sẻ session cho tất cả người dùng.',
                      style: TextStyle(fontSize: 11),
                    ),
                    trailing: OutlinedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/tg-connect');
                      },
                      child: const Text('Kết nối'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StatCard(
                    title: 'Dung lượng',
                    value: stats != null ? Formatters.formatBytes(stats.totalStorageUsedBytes) : '-',
                    icon: Icons.storage,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    title: 'Tổng file',
                    value: stats?.totalFileCount.toString() ?? '-',
                    icon: Icons.insert_drive_file,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    title: 'Thư mục',
                    value: folders.folders.length.toString(),
                    icon: Icons.folder,
                    color: Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'File gần đây',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (files.isLoading)
                const Center(child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ))
              else if (files.files.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Chưa có file nào', style: TextStyle(color: Colors.grey)),
                  ),
                )
              else
                ...files.files.take(5).map((file) => FileCard(
                  file: file,
                  onTap: () {},
                )),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    title,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}