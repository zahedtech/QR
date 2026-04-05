import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../services/scan_stats_service.dart';
import '../services/smart_store_url_builder.dart';

class SmartQrScreen extends StatefulWidget {
  const SmartQrScreen({super.key, required this.scanStats});

  final ScanStatsService scanStats;

  @override
  State<SmartQrScreen> createState() => _SmartQrScreenState();
}

class _SmartQrScreenState extends State<SmartQrScreen> {
  final _appleCtrl = TextEditingController();
  final _googleCtrl = TextEditingController();
  final _baseCtrl = TextEditingController(
    text: 'https://qr-mall.web.app/store_redirect.html',
  );

  String? _generatedUrl;

  @override
  void dispose() {
    _appleCtrl.dispose();
    _googleCtrl.dispose();
    _baseCtrl.dispose();
    super.dispose();
  }

  void _generate(AppLocalizations l10n) {
    final a = _appleCtrl.text;
    final g = _googleCtrl.text;
    final b = _baseCtrl.text;
    for (final x in [a, g, b]) {
      final err = SmartStoreUrlBuilder.validateHttpsUrl(x);
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.urlInvalid)),
        );
        return;
      }
    }
    final url = SmartStoreUrlBuilder.build(
      base: b,
      iosUrl: a,
      androidUrl: g,
    );
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.smartUrlTooLong)),
      );
      return;
    }
    setState(() => _generatedUrl = url);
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.permissionDenied)),
        );
      }
      return;
    }
    try {
      await Gal.putImageBytes(bytes, name: 'smart_qr', album: 'QR Mall');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.savedToGallery)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorWithMessage('$e'))),
        );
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
          XFile.fromData(
            bytes,
            mimeType: 'image/png',
            name: 'smart_qr.png',
          ),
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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.smartQrTab)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.storeLinksTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _urlField(
            controller: _appleCtrl,
            label: l10n.appleStoreUrl,
            icon: Icons.apple,
          ),
          const SizedBox(height: 8),
          _urlField(
            controller: _googleCtrl,
            label: l10n.googlePlayUrl,
            icon: Icons.android,
            iconColor: const Color(0xFF3DDC84),
          ),
          const SizedBox(height: 8),
          _urlField(
            controller: _baseCtrl,
            label: l10n.redirectBaseUrl,
            icon: Icons.link,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _generate(l10n),
            child: Text(l10n.generateSmartQr),
          ),
          const SizedBox(height: 24),
          _flowRow(context, cs, l10n),
          const SizedBox(height: 24),
          if (_generatedUrl != null) ...[
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: QrImageView(
                  data: _generatedUrl!,
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.qrSmartCaption,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _download(l10n),
                  icon: const Icon(Icons.download),
                  label: Text(l10n.downloadQrImage),
                ),
                const SizedBox(width: 12),
                FilledButton.tonalIcon(
                  onPressed: () => _share(l10n),
                  icon: const Icon(Icons.share),
                  label: Text(l10n.shareQr),
                ),
              ],
            ),
          ],
          const SizedBox(height: 32),
          Text(
            l10n.scanStatsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          StreamBuilder<ScanStats>(
            stream: widget.scanStats.watchGlobal(),
            builder: (context, snap) {
              if (snap.hasError) {
                return Text(l10n.errorWithMessage('${snap.error}'));
              }
              final s = snap.data ??
                  const ScanStats(total: 0, ios: 0, android: 0);
              return Column(
                children: [
                  _statTile(context, l10n.scanTotal, '${s.total}'),
                  _statTile(context, l10n.scanIos, '${s.ios}'),
                  _statTile(context, l10n.scanAndroid, '${s.android}'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _urlField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    Color? iconColor,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.url,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: iconColor),
      ),
    );
  }

  Widget _flowRow(
    BuildContext context,
    ColorScheme cs,
    AppLocalizations l10n,
  ) {
    Widget pill(String t, Color bg) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(t, style: const TextStyle(fontSize: 12)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          pill(l10n.flowOneQr, cs.surfaceContainerHighest),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.arrow_forward, size: 18),
          ),
          pill(l10n.flowDeviceCheck, cs.surfaceContainerHighest),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.arrow_forward, size: 18),
          ),
          pill('iOS → ${l10n.flowAppStore}', cs.primaryContainer),
          const SizedBox(width: 8),
          pill('Android → ${l10n.flowGooglePlay}', cs.tertiaryContainer),
        ],
      ),
    );
  }

  Widget _statTile(BuildContext context, String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
