import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../services/firestore_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.firestore});

  final FirestoreService firestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.dashboardTitle)),
      body: StreamBuilder<DashboardStats>(
        stream: firestore.watchDashboardStats(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Text(l10n.errorWithMessage('${snap.error}')),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final s = snap.data!;
          final fmt = DateFormat.yMMMd().add_Hm();
          final last = s.lastCreatedAt != null
              ? fmt.format(s.lastCreatedAt!.toLocal())
              : l10n.noneYet;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _tile(context, l10n.totalRecords, '${s.totalDocs}'),
              _tile(context, l10n.pendingLabel, '${s.pendingWrites}'),
              _tile(context, l10n.lastActivity, last),
            ],
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, String label, String value) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text(
          value,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
