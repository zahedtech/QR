import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../l10n/app_localizations.dart';
import '../services/firestore_service.dart';
import '../services/scan_stats_service.dart';
import '../services/smart_store_url_builder.dart';
import '../theme/app_theme.dart';

/// Smart store QR builder (embedded on Home). See [FirestoreService.createSmartRecord].
class SmartStoreCampaignPanel extends StatefulWidget {
  const SmartStoreCampaignPanel({
    super.key,
    required this.firestore,
    required this.scanStats,
  });

  final FirestoreService firestore;
  final ScanStatsService scanStats;

  @override
  State<SmartStoreCampaignPanel> createState() =>
      _SmartStoreCampaignPanelState();
}

class _SmartStoreCampaignPanelState extends State<SmartStoreCampaignPanel> {
  final _appleCtrl = TextEditingController();
  final _googleCtrl = TextEditingController();
  final _baseCtrl = TextEditingController(
    text: 'https://qr-mall.web.app/store_redirect.html',
  );
  final _campaignTitleCtrl = TextEditingController();

  String? _generatedUrl;
  String? _campaignId;
  bool _savedToCloud = false;

  @override
  void dispose() {
    _appleCtrl.dispose();
    _googleCtrl.dispose();
    _baseCtrl.dispose();
    _campaignTitleCtrl.dispose();
    super.dispose();
  }

  void _newCampaign() {
    setState(() {
      _generatedUrl = null;
      _campaignId = null;
      _savedToCloud = false;
      _campaignTitleCtrl.clear();
    });
  }

  void _generate(AppLocalizations l10n) {
    final a = _appleCtrl.text;
    final g = _googleCtrl.text;
    final b = _baseCtrl.text;
    for (final x in [a, g, b]) {
      final err = SmartStoreUrlBuilder.validateHttpsUrl(x);
      if (err != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.urlInvalid)));
        return;
      }
    }
    _campaignId ??= const Uuid().v4();
    final url = SmartStoreUrlBuilder.build(
      base: b,
      iosUrl: a,
      androidUrl: g,
      campaignId: _campaignId,
      ownerUid: FirebaseAuth.instance.currentUser?.uid,
    );
    if (url == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.smartUrlTooLong)));
      return;
    }
    setState(() => _generatedUrl = url);
  }

  Future<void> _saveToCatalog(AppLocalizations l10n) async {
    if (_generatedUrl == null || _campaignId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.saveBeforeShareHint)),
      );
      return;
    }
    final a = _appleCtrl.text;
    final g = _googleCtrl.text;
    final b = _baseCtrl.text;
    for (final x in [a, g, b]) {
      final err = SmartStoreUrlBuilder.validateHttpsUrl(x);
      if (err != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.urlInvalid)));
        return;
      }
    }
    final title = _campaignTitleCtrl.text.trim();
    final isCreate = !_savedToCloud;
    try {
      if (isCreate) {
        await widget.firestore.createSmartRecord(
          campaignId: _campaignId!,
          title: title.isEmpty ? null : title,
          appleUrl: a,
          googleUrl: g,
          redirectBase: b,
          payload: _generatedUrl!,
        );
      } else {
        await widget.firestore.updateSmartRecord(
          id: _campaignId!,
          campaignId: _campaignId!,
          title: title.isEmpty ? null : title,
          appleUrl: a,
          googleUrl: g,
          redirectBase: b,
        );
      }
      if (mounted) {
        setState(() => _savedToCloud = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isCreate ? l10n.campaignSaved : l10n.campaignUpdated,
            ),
          ),
        );
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorWithMessage(e.message ?? e.code))),
        );
      }
    } on ArgumentError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorWithMessage('$e'))),
        );
      }
    }
  }

  Future<Uint8List?> _qrPngBytes() async {
    final data = _generatedUrl;
    if (data == null) return null;
    final painter = QrPainter(
      data: data,
      version: QrVersions.auto,
      gapless: true,
    );
    final bd = await painter.toImageData(512.0);
    return bd?.buffer.asUint8List();
  }

  Future<void> _download(AppLocalizations l10n) async {
    final bytes = await _qrPngBytes();
    if (bytes == null) return;
    final photos = await Permission.photos.request();
    if (!photos.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.permissionDenied)));
      }
      return;
    }
    try {
      await Gal.putImageBytes(bytes, name: 'smart_qr', album: 'QR Mall');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.savedToGallery)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.errorWithMessage('$e'))));
      }
    }
  }

  Future<void> _share(AppLocalizations l10n) async {
    final bytes = await _qrPngBytes();
    final data = _generatedUrl;
    if (bytes == null || data == null) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes, mimeType: 'image/png', name: 'smart_qr.png'),
        ],
        text: data,
        subject: l10n.shareQrSubject,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final mp = AppTheme.mutedPrimary;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppTheme.surfaceLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontFamily: 'Space Grotesk',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                  children: [
                    TextSpan(
                      text: '${l10n.storeLinksTitle}\n',
                      style: TextStyle(color: mp),
                    ),
                    TextSpan(
                      text: l10n.smartStoreConfiguratorSubtitle,
                      style: TextStyle(color: cs.onSurface),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _urlField(
                context,
                controller: _appleCtrl,
                label: l10n.appleStoreUrl,
                icon: Icons.apple,
              ),
              const SizedBox(height: 16),
              _urlField(
                context,
                controller: _googleCtrl,
                label: l10n.googlePlayUrl,
                icon: Icons.android,
                iconColor: const Color(0xFF5A8F6E),
              ),
              const SizedBox(height: 16),
              _urlField(
                context,
                controller: _baseCtrl,
                label: l10n.redirectBaseUrl,
                icon: Icons.link,
              ),
              const SizedBox(height: 16),
              _plainField(
                context,
                controller: _campaignTitleCtrl,
                label: l10n.titleLabel,
                icon: Icons.label_outline,
                hint: '…',
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => _generate(l10n),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt, color: AppTheme.onMuted, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        l10n.generateSmartQr.toUpperCase(),
                        style: TextStyle(
                          color: AppTheme.onMuted,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _flowRow(context, l10n),
        const SizedBox(height: 24),
        if (_generatedUrl != null) ...[
          Center(
            child: Text(
              l10n.generatedCampaignHeading,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: mp.withValues(alpha: 0.14),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: QrImageView(
                data: _generatedUrl!,
                version: QrVersions.auto,
                size: 200,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _actionPill(
                context,
                icon: Icons.download,
                label: l10n.downloadQrImage,
                onTap: () => _download(l10n),
              ),
              const SizedBox(width: 16),
              _actionPill(
                context,
                icon: Icons.share,
                label: l10n.shareQr,
                onTap: () => _share(l10n),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _saveToCatalog(l10n),
                  child: Text(l10n.saveSmartCampaign),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _newCampaign,
                child: Text(l10n.newCampaign),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            l10n.scanCampaignTitle,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<ScanStats>(
            stream: widget.scanStats.watchCampaign(_campaignId!),
            builder: (context, snap) {
              if (snap.hasError) {
                return Text(l10n.errorWithMessage('${snap.error}'));
              }
              final s = snap.data ??
                  const ScanStats(
                    total: 0,
                    ios: 0,
                    android: 0,
                  );
              final tiles = <Widget>[
                _statTile(context, l10n.scanTotal, '${s.total}', true),
              ];
              if (s.hasModernDeviceBuckets) {
                tiles.addAll([
                  _statTile(context, l10n.scanPhone, '${s.phone}', false),
                  _statTile(context, l10n.scanTablet, '${s.tablet}', false),
                  _statTile(context, l10n.scanDesktop, '${s.desktop}', false),
                  if (s.other > 0)
                    _statTile(context, l10n.scanOther, '${s.other}', false),
                ]);
              } else {
                tiles.addAll([
                  _statTile(context, l10n.scanIos, '${s.ios}', false),
                  _statTile(context, l10n.scanAndroid, '${s.android}', false),
                ]);
              }
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: tiles,
              );
            },
          ),
        ],
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _plainField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.text,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Theme.of(context).colorScheme.outline),
            filled: true,
            fillColor: AppTheme.surfaceHigh,
            prefixIcon: Icon(icon, color: AppTheme.textSecondary),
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
                color: AppTheme.mutedPrimary.withValues(alpha: 0.85),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _urlField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    Color? iconColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: 'https://...',
            hintStyle: TextStyle(color: Theme.of(context).colorScheme.outline),
            filled: true,
            fillColor: AppTheme.surfaceHigh,
            prefixIcon: Icon(icon, color: iconColor ?? AppTheme.textSecondary),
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
                color: AppTheme.mutedPrimary.withValues(alpha: 0.85),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _flowRow(BuildContext context, AppLocalizations l10n) {
    Widget pill(String t, Color bg, Color textColor) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          t,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      );
    }

    final mp = AppTheme.mutedPrimary;
    final acc = AppTheme.accentSubdued;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          pill(
            l10n.flowOneQr,
            AppTheme.surfaceHigh,
            Theme.of(context).colorScheme.onSurface,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward, size: 16, color: mp),
          ),
          pill(
            l10n.flowDeviceCheck,
            AppTheme.surfaceHigh,
            Theme.of(context).colorScheme.onSurface,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward, size: 16, color: mp),
          ),
          pill('iOS → ${l10n.flowAppStore}', mp.withValues(alpha: 0.12), mp),
          const SizedBox(width: 8),
          pill(
            'Android → ${l10n.flowGooglePlay}',
            acc.withValues(alpha: 0.12),
            acc,
          ),
        ],
      ),
    );
  }

  Widget _actionPill(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceHigh,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.outline.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppTheme.mutedPrimary.withValues(alpha: 0.9),
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(
    BuildContext context,
    String label,
    String value,
    bool glowing,
  ) {
    final mp = AppTheme.mutedPrimary;
    final onSurf = Theme.of(context).colorScheme.onSurface;
    return Container(
      width: 128,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLow,
        borderRadius: BorderRadius.circular(16),
        border: glowing ? Border.all(color: mp.withValues(alpha: 0.45)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: glowing ? mp : onSurf,
              shadows: glowing
                  ? [Shadow(color: mp.withValues(alpha: 0.4), blurRadius: 10)]
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
