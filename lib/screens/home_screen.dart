import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/qr_record.dart';
import '../services/device_service.dart';
import '../services/firestore_service.dart';
import '../widgets/qr_display.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.firestore});

  final FirestoreService firestore;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _titleCtrl = TextEditingController();
  final _payloadCtrl = TextEditingController();
  QrRecord? _selected;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _payloadCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(AppLocalizations l10n) async {
    final err = QrRecord.validatePayload(_payloadCtrl.text);
    if (err == 'empty') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.payloadEmpty)),
      );
      return;
    }
    if (err == 'tooLong') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.payloadTooLong)),
      );
      return;
    }
    final title = _titleCtrl.text.trim();
    try {
      await widget.firestore.createRecord(
        title: title.isEmpty ? null : title,
        payload: _payloadCtrl.text,
      );
      if (mounted) {
        _payloadCtrl.clear();
        _titleCtrl.clear();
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _titleCtrl,
                  decoration: InputDecoration(labelText: l10n.titleLabel),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _payloadCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: l10n.payloadLabel),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => _save(l10n),
                  child: Text(l10n.save),
                ),
                const Divider(height: 24),
                ListTile(
                  leading: const Icon(Icons.phone_android),
                  title: Text(l10n.platformLabel),
                  subtitle: Text(DeviceService.platformLabel),
                  trailing: TextButton(
                    onPressed: DeviceService.openStoreListing,
                    child: Text(l10n.openStore),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<QrRecord>>(
              stream: widget.firestore.watchRecords(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(
                    child: Text(l10n.errorWithMessage('${snap.error}')),
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snap.data!;
                if (list.isEmpty) {
                  return Center(child: Text(l10n.emptyList));
                }
                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final r = list[i];
                    final sel = _selected?.id == r.id;
                    return ListTile(
                      selected: sel,
                      title: Text(
                        r.title?.isNotEmpty == true ? r.title! : r.payload,
                      ),
                      subtitle: Text(_syncLabel(l10n, r.syncStatus)),
                      onTap: () => setState(() => _selected = r),
                    );
                  },
                );
              },
            ),
          ),
          if (_selected != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: QrDisplay(data: _selected!.payload, size: 180),
            ),
        ],
      ),
    );
  }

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
}
