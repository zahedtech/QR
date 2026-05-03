import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/firestore_service.dart';
import '../services/hub_link_url_builder.dart';
import '../services/scan_stats_service.dart';
import '../theme/app_theme.dart';
import '../widgets/smart_store_campaign_panel.dart';

enum _HomeCreateMode { simpleLink, smartStore }

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.firestore,
    required this.scanStats,
  });

  final FirestoreService firestore;
  final ScanStatsService scanStats;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _titleCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();

  _HomeCreateMode _mode = _HomeCreateMode.simpleLink;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _destinationCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSimpleLink(AppLocalizations l10n) async {
    final urlErr = HubLinkUrlBuilder.validateHttpsUrl(_destinationCtrl.text);
    if (urlErr == 'empty') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.destinationUrlEmpty)));
      return;
    }
    if (urlErr != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.urlInvalid)));
      return;
    }
    final title = _titleCtrl.text.trim();
    try {
      await widget.firestore.createRecord(
        title: title.isEmpty ? null : title,
        destinationUrl: _destinationCtrl.text.trim(),
      );
      if (mounted) {
        _destinationCtrl.clear();
        _titleCtrl.clear();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.save)));
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorWithMessage(e.message ?? e.code))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final mp = AppTheme.mutedPrimary;
    final mpDim = AppTheme.mutedPrimaryDim;
    final onMuted = AppTheme.onMuted;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.qr_code_2, color: mp),
            const SizedBox(width: 8),
            Text(
              l10n.homeTitle,
              style: TextStyle(
                color: mp,
                fontFamily: 'Space Grotesk',
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: SegmentedButton<_HomeCreateMode>(
              segments: [
                ButtonSegment(
                  value: _HomeCreateMode.simpleLink,
                  label: Text(l10n.homeSegmentSimpleLink),
                  icon: const Icon(Icons.link, size: 18),
                ),
                ButtonSegment(
                  value: _HomeCreateMode.smartStore,
                  label: Text(l10n.homeSegmentSmartStore),
                  icon: const Icon(Icons.storefront_outlined, size: 18),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) {
                setState(() => _mode = s.first);
              },
            ),
          ),
          Expanded(
            child: _mode == _HomeCreateMode.simpleLink
                ? ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    children: [
                      Text(
                        'ENGINEERED PRECISION',
                        style: TextStyle(
                          color: mpDim,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                          children: [
                            TextSpan(
                              text: '${l10n.homeSimpleHeroLine1}\n',
                              style: TextStyle(color: cs.onSurface),
                            ),
                            TextSpan(
                              text: l10n.homeSimpleHeroLine2,
                              style: TextStyle(
                                color: mp,
                                shadows: [
                                  Shadow(
                                    color: mp.withValues(alpha: 0.35),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.catalogHeroSubtitle,
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.homeSimpleHubSubtitle,
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLow,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildInputLabel(context, l10n.titleLabel),
                            const SizedBox(height: 8),
                            _buildTextField(
                              context,
                              _titleCtrl,
                              l10n.homeTitleHint,
                            ),
                            const SizedBox(height: 16),
                            _buildInputLabel(context, l10n.destinationUrlLabel),
                            const SizedBox(height: 8),
                            _buildTextField(
                              context,
                              _destinationCtrl,
                              'https://…',
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: () => _saveSimpleLink(l10n),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.bolt, color: onMuted, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.saveHomeQr.toUpperCase(),
                                    style: TextStyle(
                                      color: onMuted,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  )
                : SmartStoreCampaignPanel(
                    firestore: widget.firestore,
                    scanStats: widget.scanStats,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputLabel(BuildContext context, String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppTheme.textSecondary,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context,
    TextEditingController controller,
    String hint,
  ) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      style: TextStyle(color: cs.onSurface),
      keyboardType: controller == _destinationCtrl
          ? TextInputType.url
          : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: cs.outline),
        filled: true,
        fillColor: AppTheme.surfaceHigh,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppTheme.mutedPrimary.withValues(alpha: 0.8),
          ),
        ),
      ),
    );
  }
}
