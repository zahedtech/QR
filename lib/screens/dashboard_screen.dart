import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/qr_record.dart';
import '../services/firestore_service.dart';
import '../services/scan_stats_service.dart';
import '../theme/app_theme.dart';

/// Statistics for the signed-in user only (per-link charts via redirect path).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.firestore,
    required this.scanStats,
  });

  final FirestoreService firestore;
  final ScanStatsService scanStats;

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
            Icon(Icons.analytics_outlined, color: mp),
            const SizedBox(width: 8),
            Text(
              l10n.dashboardTitle,
              style: TextStyle(
                color: mp,
                fontFamily: 'Space Grotesk',
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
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
      body: StreamBuilder<DashboardStats>(
        stream: firestore.watchDashboardStats(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text(l10n.errorWithMessage('${snap.error}')));
          }
          if (!snap.hasData) {
            return Center(
              child: CircularProgressIndicator(color: AppTheme.mutedPrimary),
            );
          }
          final s = snap.data!;
          final fmt = DateFormat.yMMMd().add_Hm();
          final last = s.lastCreatedAt != null
              ? fmt.format(s.lastCreatedAt!.toLocal())
              : l10n.noneYet;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            children: [
              Text(
                l10n.statisticsSubtitleUserOnly,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              StreamBuilder<int>(
                stream: firestore.watchUserTotalScans(),
                builder: (context, totalSnap) {
                  final totalUser = totalSnap.data ?? 0;
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.mutedPrimary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.touch_app_outlined, color: mp, size: 28),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.userTotalScansTitle,
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$totalUser',
                                style: TextStyle(
                                  fontFamily: 'Space Grotesk',
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: mp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _summaryMiniCard(
                      context,
                      l10n.totalRecords,
                      '${s.totalDocs}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _summaryMiniCard(
                      context,
                      l10n.lastActivity,
                      last,
                      smallValue: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                l10n.scanStatsTitle,
                style: TextStyle(
                  fontFamily: 'Space Grotesk',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              StreamBuilder<List<QrRecord>>(
                stream: firestore.watchRecords(),
                builder: (context, recSnap) {
                  if (recSnap.hasError) {
                    return Text(l10n.errorWithMessage('${recSnap.error}'));
                  }
                  final list = recSnap.data ?? [];
                  if (list.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 24, bottom: 48),
                      child: Text(
                        l10n.statisticsEmpty,
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final r in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _PerLinkStatsCard(
                            record: r,
                            scanStats: scanStats,
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 64),
            ],
          );
        },
      ),
    );
  }

  Widget _summaryMiniCard(
    BuildContext context,
    String label,
    String value, {
    bool smallValue = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Space Grotesk',
              fontSize: smallValue ? 15 : 22,
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
            maxLines: smallValue ? 2 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PerLinkStatsCard extends StatelessWidget {
  const _PerLinkStatsCard({
    required this.record,
    required this.scanStats,
  });

  final QrRecord record;
  final ScanStatsService scanStats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final mp = AppTheme.mutedPrimary;

    final titleText = record.title?.isNotEmpty == true
        ? record.title!
        : (record.kind == QrRecordKind.smartStore
            ? l10n.untitledCampaign
            : (record.isHubHome
                ? (record.destinationUrl ?? record.payload)
                : record.payload));

    if (record.kind == QrRecordKind.home && record.isLegacyPlainHome) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.outline.withValues(alpha: 0.25)),
        ),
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
            const SizedBox(height: 8),
            Text(
              l10n.statisticsLegacyNote,
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.savedQrScanCount(record.scanCount.toString()),
              style: TextStyle(
                fontSize: 13,
                color: mp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    final stream = record.kind == QrRecordKind.smartStore
        ? scanStats.watchCampaign(record.campaignId ?? record.id)
        : scanStats.watchHubLink(record.id);

    return StreamBuilder<ScanStats>(
      stream: stream,
      builder: (context, stSnap) {
        if (stSnap.hasError) {
          return Text(l10n.errorWithMessage('${stSnap.error}'));
        }
        final st = stSnap.data ??
            const ScanStats(
              total: 0,
              ios: 0,
              android: 0,
            );

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.outline.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      titleText,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceHigh,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      record.kind == QrRecordKind.smartStore
                          ? l10n.recordKindSmart
                          : l10n.recordKindHome,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: mp,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${l10n.scanTotal}: ${st.total}',
                style: TextStyle(
                  fontSize: 13,
                  color: mp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: st.total == 0
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.statisticsNoScansYet,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    : _ScanBarChart(stats: st),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScanBarChart extends StatelessWidget {
  const _ScanBarChart({required this.stats});

  final ScanStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    late final List<_BarSlice> slices;
    if (stats.hasModernDeviceBuckets) {
      slices = [
        _BarSlice(l10n.scanPhone, stats.phone.toDouble(), AppTheme.mutedPrimary),
        _BarSlice(l10n.scanTablet, stats.tablet.toDouble(), const Color(0xFF5A8F6E)),
        _BarSlice(l10n.scanDesktop, stats.desktop.toDouble(), cs.tertiary),
        _BarSlice(l10n.scanOther, stats.other.toDouble(), AppTheme.textSecondary),
      ];
    } else {
      slices = [
        _BarSlice(l10n.scanIos, stats.ios.toDouble(), AppTheme.mutedPrimary),
        _BarSlice(l10n.scanAndroid, stats.android.toDouble(), const Color(0xFF5A8F6E)),
      ];
    }

    final maxY = slices.fold<double>(
      1,
      (m, x) => x.value > m ? x.value : m,
    );
    final niceMax = maxY < 5 ? 5.0 : (maxY * 1.15).ceilToDouble();

    return BarChart(
      BarChartData(
        maxY: niceMax,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: niceMax > 10 ? niceMax / 5 : 1,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppTheme.outline.withValues(alpha: 0.2),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: niceMax > 10 ? niceMax / 5 : 1,
              getTitlesWidget: (v, m) => Text(
                v.toInt().toString(),
                style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (i, m) {
                final idx = i.toInt();
                if (idx < 0 || idx >= slices.length) {
                  return const SizedBox.shrink();
                }
                final raw = slices[idx].label;
                final short = raw.length > 8 ? '${raw.substring(0, 7)}…' : raw;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    short,
                    style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (var i = 0; i < slices.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: slices[i].value,
                  width: 18,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                  color: slices[i].color,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _BarSlice {
  _BarSlice(this.label, this.value, this.color);

  final String label;
  final double value;
  final Color color;
}
