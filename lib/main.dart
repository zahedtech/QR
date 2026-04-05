import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'screens/dashboard_screen.dart';
import 'screens/home_screen.dart';
import 'screens/smart_qr_screen.dart';
import 'services/firestore_service.dart';
import 'services/scan_stats_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final firestore = FirestoreService();
  final scanStats = ScanStatsService();
  runApp(
    QrMallApp(
      firestore: firestore,
      scanStats: scanStats,
    ),
  );
}

class QrMallApp extends StatefulWidget {
  const QrMallApp({
    super.key,
    required this.firestore,
    required this.scanStats,
  });

  final FirestoreService firestore;
  final ScanStatsService scanStats;

  @override
  State<QrMallApp> createState() => _QrMallAppState();
}

class _QrMallAppState extends State<QrMallApp> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.dark(),
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: IndexedStack(
              index: _index,
              children: [
                SmartQrScreen(scanStats: widget.scanStats),
                HomeScreen(firestore: widget.firestore),
                DashboardScreen(firestore: widget.firestore),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.qr_code_2_outlined),
                  selectedIcon: const Icon(Icons.qr_code_2),
                  label: l10n.smartQrTab,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: l10n.homeTitle,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.analytics_outlined),
                  selectedIcon: const Icon(Icons.analytics),
                  label: l10n.dashboardTitle,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
