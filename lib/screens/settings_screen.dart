import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onSignOut,
  });

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final mp = AppTheme.mutedPrimary;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.settings_outlined, color: mp),
            const SizedBox(width: 8),
            Text(
              l10n.settingsTitle,
              style: TextStyle(
                color: mp,
                fontFamily: 'Space Grotesk',
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Color(0x33484847),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        children: [
          Text(
            l10n.settingsAccountSummary,
            style: TextStyle(
              color: AppTheme.mutedPrimaryDim,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: cs.outline.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.email ?? l10n.settingsNoEmail,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                if (user?.uid != null) ...[
                  const SizedBox(height: 12),
                  SelectableText(
                    user!.uid,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: onSignOut,
            icon: Icon(Icons.logout, color: AppTheme.onMuted),
            label: Text(
              l10n.signOut,
              style: TextStyle(
                color: AppTheme.onMuted,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
