import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/home_screen.dart';
import 'screens/saved_qr_catalog_screen.dart';
import 'screens/settings_screen.dart';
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

/// Maps the platform locale to [ar] or [en]; any other language defaults to Arabic (spec 005).
Locale resolveAppLocale(Locale platformLocale) {
  for (final s in AppLocalizations.supportedLocales) {
    if (s.languageCode == platformLocale.languageCode) return s;
  }
  return const Locale('ar');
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

class _QrMallAppState extends State<QrMallApp> with WidgetsBindingObserver {
  late Locale _resolvedLocale;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resolvedLocale = resolveAppLocale(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final next = resolveAppLocale(
        WidgetsBinding.instance.platformDispatcher.locale,
      );
      if (next != _resolvedLocale) {
        setState(() => _resolvedLocale = next);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      key: ValueKey(_resolvedLocale),
      debugShowCheckedModeBanner: false,
      locale: _resolvedLocale,
      localeListResolutionCallback: (locales, supported) {
        final list = locales ?? const <Locale>[];
        if (list.isEmpty) return const Locale('ar');
        for (final locale in list) {
          for (final s in supported) {
            if (s.languageCode == locale.languageCode) return s;
          }
        }
        return const Locale('ar');
      },
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.dark(),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snap.data == null) {
            return const AuthScreen();
          }
          return QrMallShell(
            firestore: widget.firestore,
            scanStats: widget.scanStats,
          );
        },
      ),
    );
  }
}

class QrMallShell extends StatefulWidget {
  const QrMallShell({
    super.key,
    required this.firestore,
    required this.scanStats,
  });

  final FirestoreService firestore;
  final ScanStatsService scanStats;

  @override
  State<QrMallShell> createState() => _QrMallShellState();
}

class _QrMallShellState extends State<QrMallShell> {
  int _index = 0;

  Future<void> _signOut() => FirebaseAuth.instance.signOut();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            firestore: widget.firestore,
            scanStats: widget.scanStats,
          ),
          SavedQrCatalogScreen(
            firestore: widget.firestore,
          ),
          DashboardScreen(
            firestore: widget.firestore,
            scanStats: widget.scanStats,
          ),
          SettingsScreen(
            onSignOut: _signOut,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.homeTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.link_outlined),
            selectedIcon: const Icon(Icons.link),
            label: l10n.savedQrTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.analytics_outlined),
            selectedIcon: const Icon(Icons.analytics),
            label: l10n.dashboardTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.settingsTitle,
          ),
        ],
      ),
    );
  }
}
