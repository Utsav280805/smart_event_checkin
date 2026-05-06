import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../providers/active_event_notifier.dart';
import '../providers/checkins_provider.dart';
import '../providers/dashboard_stats_provider.dart';
import '../providers/dependencies.dart';
import '../widgets/crowd_status_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/event_capacity_bar.dart';
import '../widgets/gradient_stat_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              ref.invalidate(dashboardStatsProvider);
              ref.invalidate(activeEventProvider);
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Switch Event',
            onPressed: () => context.push('/setup'),
            icon: const Icon(Icons.swap_horiz_outlined),
          ),
        ],
      ),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          title: 'Dashboard Unavailable',
          message: e.toString(),
          icon: Icons.error_outline,
          action: FilledButton(
            onPressed: () {
              ref.invalidate(dashboardStatsProvider);
              ref.invalidate(activeEventProvider);
            },
            child: const Text('Retry'),
          ),
        ),
        data: (stats) {
          if (stats == null) {
            return EmptyState(
              title: 'No Active Event',
              message: 'Create or select an event to see live attendance.',
              icon: Icons.event_busy_outlined,
              action: FilledButton(
                onPressed: () => context.go('/setup'),
                child: const Text('Go to Event Setup'),
              ),
            );
          }

          final df = DateFormat('EEE, d MMM • hh:mm a');

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dashboardStatsProvider);
              await ref.read(dashboardStatsProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                // Event header card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        scheme.primaryContainer,
                        scheme.secondaryContainer,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stats.event.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              df.format(stats.event.startTime.toLocal()),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      color: scheme.onSecondaryContainer
                                          .withValues(alpha: 0.75)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      CrowdStatusChip(status: stats.crowd),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Unsynced badge
                if (stats.unsynced > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(children: [
                      Icon(Icons.cloud_upload_outlined,
                          size: 16, color: scheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        '${stats.unsynced} records pending sync',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ]),
                  ),
                // Stat cards
                LayoutBuilder(
                  builder: (context, c) {
                    final wide = c.maxWidth >= 620;
                    final checkedInCard = GradientStatCard(
                      title: 'Checked In',
                      value: '${stats.checkedIn}',
                      subtitle: stats.event.capacity > 0
                          ? '${stats.remaining} spots remaining'
                          : 'No capacity limit set',
                      icon: Icons.how_to_reg_rounded,
                      gradient: LinearGradient(colors: [
                        scheme.primary,
                        scheme.primary.withValues(alpha: 0.7),
                      ]),
                      progress: stats.event.capacity > 0
                          ? stats.fillRatio
                          : null,
                    );
                    final occupancyCard = GradientStatCard(
                      title: 'Occupancy',
                      value: stats.event.capacity > 0
                          ? '${(stats.fillRatio * 100).round()}%'
                          : '—',
                      subtitle: stats.event.capacity > 0
                          ? 'Capacity: ${stats.event.capacity}'
                          : 'Set capacity in event setup',
                      icon: Icons.donut_large_rounded,
                      gradient: LinearGradient(colors: [
                        scheme.tertiary,
                        scheme.secondary.withValues(alpha: 0.85),
                      ]),
                      progress: stats.event.capacity > 0
                          ? stats.fillRatio
                          : null,
                    );
                    if (wide) {
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: checkedInCard),
                            const SizedBox(width: 12),
                            Expanded(child: occupancyCard),
                          ],
                        ),
                      );
                    }
                    return Column(children: [
                      checkedInCard,
                      const SizedBox(height: 12),
                      occupancyCard,
                    ]);
                  },
                ),
                const SizedBox(height: 16),
                // Capacity progress bar
                if (stats.event.capacity > 0) ...[
                  EventCapacityBar(
                    checkedIn: stats.checkedIn,
                    capacity: stats.event.capacity,
                  ),
                  const SizedBox(height: 16),
                ],
                // Recent check-ins
                _RecentCheckIns(eventId: stats.event.id),
                const SizedBox(height: 16),
                // Sync tile
                Card(
                  child: ListTile(
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.cloud_sync_outlined,
                          color: scheme.onPrimaryContainer, size: 20),
                    ),
                    title: const Text('Sync Now'),
                    subtitle: const Text('Upload pending records to server'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final ev = await ref.read(activeEventProvider.future);
                      if (ev == null) {
                        messenger.showSnackBar(const SnackBar(
                            content: Text('No active event.')));
                        return;
                      }
                      final n = await ref
                          .read(syncServiceProvider)
                          .syncEvent(ev.id);
                      ref.invalidate(dashboardStatsProvider);
                      ref.invalidate(checkInsForEventProvider(ev.id));
                      messenger.showSnackBar(SnackBar(
                          content: Text(n == 0
                              ? 'Nothing to sync.'
                              : 'Synced $n record(s).')));
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RecentCheckIns extends ConsumerWidget {
  const _RecentCheckIns({required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(checkInsForEventProvider(eventId));
    final scheme = Theme.of(context).colorScheme;
    final df = DateFormat.jm();

    return logsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (logs) {
        if (logs.isEmpty) return const SizedBox.shrink();
        final recent = logs.take(5).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Recent Check-ins',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800)),
              Text('${logs.length} total',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      )),
            ]),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (int i = 0; i < recent.length; i++) ...[
                    ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor:
                            scheme.primaryContainer.withValues(alpha: 0.6),
                        child: Text(
                          recent[i].participantName.isNotEmpty
                              ? recent[i].participantName.characters.first.toUpperCase()
                              : recent[i].participantId.characters.first.toUpperCase(),
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: scheme.onPrimaryContainer),
                        ),
                      ),
                      title: Text(
                        recent[i].participantName.isEmpty
                            ? recent[i].participantId
                            : recent[i].participantName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(recent[i].participantId),
                      trailing: Text(
                        df.format(recent[i].timestamp.toLocal()),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                    if (i < recent.length - 1)
                      Divider(
                          height: 1,
                          indent: 56,
                          color: scheme.outlineVariant.withValues(alpha: 0.5)),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
