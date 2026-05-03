import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/qr_record.dart';
import '../services/firestore_service.dart';
import '../services/hub_link_url_builder.dart';
import '../services/smart_store_url_builder.dart';
import '../theme/app_theme.dart';
import '../widgets/qr_display.dart';

/// Lists saved QR records — preview, hub destination edit, legacy edit, delete.
class SavedQrCatalogScreen extends StatefulWidget {
  const SavedQrCatalogScreen({
    super.key,
    required this.firestore,
  });

  final FirestoreService firestore;

  @override
  State<SavedQrCatalogScreen> createState() => _SavedQrCatalogScreenState();
}

class _SavedQrCatalogScreenState extends State<SavedQrCatalogScreen> {
  QrRecord? _selected;

  String _syncLabel(AppLocalizations l10n, SyncStatus s) {
    switch (s) {
      case SyncStatus.pending:
        return l10n.syncPending;
      case SyncStatus.synced:
        return l10n.syncSynced;
      case SyncStatus.failed:
        return l10n.syncFailed;
    }
  }

  Future<void> _migrateLegacy(AppLocalizations l10n, QrRecord r) async {
    try {
      await widget.firestore.migrateLegacyHomeToHub(recordId: r.id);
      if (mounted) {
        setState(() => _selected = null);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.catalogMigrateSuccess)));
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorWithMessage(e.message ?? e.code))),
        );
      }
    } on ArgumentError {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.urlInvalid)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorWithMessage('$e'))),
        );
      }
    }
  }

  Future<void> _confirmDelete(AppLocalizations l10n, QrRecord r) async {
    final cancel = MaterialLocalizations.of(context).cancelButtonLabel;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.catalogDeleteConfirmTitle),
        content: Text(l10n.catalogDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.catalogDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await widget.firestore.deleteRecord(r.id);
      if (mounted) {
        setState(() {
          if (_selected?.id == r.id) _selected = null;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.catalogDeleteDone)));
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorWithMessage(e.message ?? e.code))),
        );
      }
    }
  }

  Future<void> _editRecord(AppLocalizations l10n, QrRecord r) async {
    final cancel = MaterialLocalizations.of(context).cancelButtonLabel;
    if (r.kind == QrRecordKind.home && r.isHubHome) {
      final titleCtrl = TextEditingController(text: r.title ?? '');
      final destCtrl = TextEditingController(text: r.destinationUrl ?? '');
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.editRecord),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.stableScanUrlLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  r.payload,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: l10n.titleLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: destCtrl,
                  maxLines: 3,
                  keyboardType: TextInputType.url,
                  decoration:
                      InputDecoration(labelText: l10n.destinationUrlLabel),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.save),
            ),
          ],
        ),
      );
      if (confirmed != true) {
        titleCtrl.dispose();
        destCtrl.dispose();
        return;
      }
      final destText = destCtrl.text.trim();
      final titleTextTrim = titleCtrl.text.trim();
      titleCtrl.dispose();
      destCtrl.dispose();
      if (!mounted) return;
      final urlErr = HubLinkUrlBuilder.validateHttpsUrl(destText);
      if (urlErr != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.urlInvalid)));
        return;
      }
      try {
        await widget.firestore.updateHubHomeRecord(
          id: r.id,
          title: titleTextTrim.isEmpty ? null : titleTextTrim,
          destinationUrl: destText,
        );
        if (mounted) {
          setState(() {
            _selected = QrRecord(
              id: r.id,
              title: titleTextTrim.isEmpty ? null : titleTextTrim,
              payload: r.payload,
              destinationUrl: destText,
              createdAt: r.createdAt,
              syncStatus: r.syncStatus,
              kind: r.kind,
              scanCount: r.scanCount,
            );
          });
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
      } on ArgumentError {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.urlInvalid)));
        }
      }
      return;
    }

    if (r.kind == QrRecordKind.home && r.isLegacyPlainHome) {
      final titleCtrl = TextEditingController(text: r.title ?? '');
      final payloadCtrl = TextEditingController(text: r.payload);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.editRecord),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: l10n.titleLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: payloadCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: l10n.payloadLabel),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.save),
            ),
          ],
        ),
      );
      if (confirmed != true) {
        titleCtrl.dispose();
        payloadCtrl.dispose();
        return;
      }
      final payloadText = payloadCtrl.text;
      final titleText = titleCtrl.text.trim();
      titleCtrl.dispose();
      payloadCtrl.dispose();
      if (!mounted) return;
      final err = QrRecord.validatePayload(payloadText);
      if (err == 'empty') {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.payloadEmpty)));
        return;
      }
      if (err == 'tooLong') {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.payloadTooLong)));
        return;
      }
      try {
        await widget.firestore.updateLegacyHomeRecord(
          id: r.id,
          title: titleText.isEmpty ? null : titleText,
          payload: payloadText,
        );
        if (mounted) {
          setState(() {
            _selected = QrRecord(
              id: r.id,
              title: titleText.isEmpty ? null : titleText,
              payload: payloadText.trim(),
              destinationUrl: null,
              createdAt: r.createdAt,
              syncStatus: r.syncStatus,
              kind: r.kind,
              scanCount: r.scanCount,
            );
          });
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
      return;
    }

    final cid = r.campaignId ?? r.id;
    final titleCtrl = TextEditingController(text: r.title ?? '');
    final appleCtrl = TextEditingController(text: r.appleUrl ?? '');
    final googleCtrl = TextEditingController(text: r.googleUrl ?? '');
    final baseCtrl = TextEditingController(
      text: r.redirectBase ?? 'https://qr-mall.web.app/store_redirect.html',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.editRecord),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: l10n.titleLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: appleCtrl,
                decoration: InputDecoration(labelText: l10n.appleStoreUrl),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: googleCtrl,
                decoration: InputDecoration(labelText: l10n.googlePlayUrl),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: baseCtrl,
                decoration: InputDecoration(labelText: l10n.redirectBaseUrl),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (ok != true) {
      titleCtrl.dispose();
      appleCtrl.dispose();
      googleCtrl.dispose();
      baseCtrl.dispose();
      return;
    }
    final apple = appleCtrl.text;
    final google = googleCtrl.text;
    final base = baseCtrl.text;
    final titleText = titleCtrl.text.trim();
    titleCtrl.dispose();
    appleCtrl.dispose();
    googleCtrl.dispose();
    baseCtrl.dispose();
    if (!mounted) return;
    for (final x in [apple, google, base]) {
      final verr = SmartStoreUrlBuilder.validateHttpsUrl(x);
      if (verr != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.urlInvalid)));
        return;
      }
    }
    final t = titleText;
    try {
      await widget.firestore.updateSmartRecord(
        id: r.id,
        campaignId: cid,
        title: t.isEmpty ? null : t,
        appleUrl: apple,
        googleUrl: google,
        redirectBase: base,
      );
      if (mounted) {
        final built = SmartStoreUrlBuilder.build(
          base: base,
          iosUrl: apple,
          androidUrl: google,
          campaignId: cid,
          ownerUid: FirebaseAuth.instance.currentUser?.uid,
        );
        setState(() {
          _selected = QrRecord(
            id: r.id,
            title: t.isEmpty ? null : t,
            payload: built ?? r.payload,
            destinationUrl: null,
            createdAt: r.createdAt,
            syncStatus: r.syncStatus,
            kind: QrRecordKind.smartStore,
            campaignId: cid,
            appleUrl: apple.trim(),
            googleUrl: google.trim(),
            redirectBase: base.trim(),
            scanCount: r.scanCount,
          );
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.campaignUpdated)));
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final mp = AppTheme.mutedPrimary;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.folder_open, color: mp),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.catalogPageTitle,
                style: TextStyle(
                  color: mp,
                  fontFamily: 'Space Grotesk',
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        children: [
          Text(
            l10n.catalogPageSubtitle,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          StreamBuilder<List<QrRecord>>(
            stream: widget.firestore.watchRecords(),
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(
                  child: Text(l10n.errorWithMessage('${snap.error}')),
                );
              }
              if (!snap.hasData) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(48),
                    child: CircularProgressIndicator(color: mp),
                  ),
                );
              }
              final list = snap.data!;
              if (list.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      l10n.emptyList,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                );
              }
              return ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final r = list[i];
                  final sel = _selected?.id == r.id;
                  final titleText = r.title?.isNotEmpty == true
                      ? r.title!
                      : (r.kind == QrRecordKind.smartStore
                          ? l10n.untitledCampaign
                          : (r.isHubHome
                              ? (r.destinationUrl ?? r.payload)
                              : r.payload));

                  return InkWell(
                    onTap: () => setState(() => _selected = r),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceLow,
                        borderRadius: BorderRadius.circular(16),
                        border: sel
                            ? Border.all(color: mp.withValues(alpha: 0.45))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceHigh,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: cs.outline.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Icon(
                              Icons.qr_code_2,
                              color: mp.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  titleText,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: cs.onSurface,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceHigh,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        r.kind == QrRecordKind.smartStore
                                            ? l10n.recordKindSmart
                                            : l10n.recordKindHome,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: mp.withValues(alpha: 0.95),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.schedule,
                                      size: 14,
                                      color: AppTheme.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _syncLabel(l10n, r.syncStatus),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.savedQrScanCount('${r.scanCount}'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.mutedPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: mp, size: 22),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          if (_selected != null) ...[
            const SizedBox(height: 28),
            Text(
              l10n.catalogDetailSection,
              style: TextStyle(
                fontFamily: 'Space Grotesk',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.savedQrScanCount('${_selected!.scanCount}'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.mutedPrimary,
              ),
            ),
            if (_selected!.kind == QrRecordKind.home &&
                _selected!.isLegacyPlainHome) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accentSubdued.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.mutedPrimary.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.legacyPlainQrBanner,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.tonal(
                      onPressed: () =>
                          _migrateLegacy(l10n, _selected!),
                      child: Text(l10n.catalogMigrateToHub),
                    ),
                  ],
                ),
              ),
            ],
            if (_selected!.isHubHome) ...[
              const SizedBox(height: 12),
              Text(
                l10n.stableScanUrlLabel,
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                _selected!.payload,
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.destinationCurrentLabel,
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(
                _selected!.destinationUrl ?? '',
                style: TextStyle(
                  fontSize: 13,
                  color: cs.onSurface,
                  height: 1.4,
                ),
              ),
            ] else if (_selected!.kind == QrRecordKind.home) ...[
              const SizedBox(height: 12),
              SelectableText(
                _selected!.payload,
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              SelectableText(
                _selected!.payload,
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => _editRecord(l10n, _selected!),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  label: Text(l10n.editRecord),
                ),
                OutlinedButton.icon(
                  onPressed: () => _confirmDelete(l10n, _selected!),
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: Text(l10n.catalogDelete),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: mp.withValues(alpha: 0.12),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: QrDisplay(data: _selected!.payload, size: 220),
            ),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
