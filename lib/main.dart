import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'providers/auth_provider.dart';
import 'providers/download_provider.dart';
import 'providers/files_provider.dart';
import 'providers/folders_provider.dart';
import 'providers/storage_provider.dart';
import 'providers/theme_provider.dart';
import 'utils/theme.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tg_connect_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Check if running on desktop for window manager
  bool isDesktop = false;
  try {
    await windowManager.ensureInitialized();
    isDesktop = true;
  } catch (_) {
    // Window manager not available on mobile/web
  }

  runApp(TelegramDriveApp(isDesktop: isDesktop));

  // Set window min size after binding
  if (isDesktop) {
    windowManager.setMinimumSize(const Size(800, 600));
  }
}

class TelegramDriveApp extends StatefulWidget {
  final bool isDesktop;
  const TelegramDriveApp({Key? key, required this.isDesktop}) : super(key: key);

  @override
  State<TelegramDriveApp> createState() => _TelegramDriveAppState();
}

class _TelegramDriveAppState extends State<TelegramDriveApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => FilesProvider()),
        ChangeNotifierProvider(create: (_) => FoldersProvider()),
        ChangeNotifierProvider(create: (_) => StorageProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..init()),
        ChangeNotifierProvider(create: (_) => DownloadProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const AppRoot(),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/tg-connect': (context) => const TgConnectScreen(),
              '/settings': (context) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}

class AppRoot extends StatelessWidget {
  const AppRoot({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!authProvider.isLoggedIn) {
          return const LoginScreen();
        }

        return const HomeScreen();
      },
    );
  }
}