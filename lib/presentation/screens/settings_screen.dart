import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/active_event_notifier.dart';
import '../providers/checkins_provider.dart';
import '../providers/dashboard_stats_provider.dart';
import '../providers/dependencies.dart';
import '../providers/events_list_provider.dart';
import '../providers/theme_mode_notifier.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeNotifierProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & About')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader('Appearance'),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.brightness_auto_outlined)),
                      ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_outlined)),
                      ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_outlined)),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (s) =>
                        ref.read(themeModeNotifierProvider.notifier).set(s.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          _SectionHeader('Offline & Sync'),
          const SizedBox(height: 10),
          Card(
            child: Column(children: [
              ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.cloud_sync_outlined,
                      color: scheme.onPrimaryContainer, size: 20),
                ),
                title: const Text('Sync Pending Check-ins'),
                subtitle: const Text('Simulates uploading unsynced rows.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final ev = await ref.read(activeEventProvider.future);
                  if (ev == null) {
                    messenger.showSnackBar(
                      const SnackBar(content: Text('No active event.')),
                    );
                    return;
                  }
                  final n =
                      await ref.read(syncServiceProvider).syncEvent(ev.id);
                  ref.invalidate(dashboardStatsProvider);
                  ref.invalidate(checkInsForEventProvider(ev.id));
                  messenger.showSnackBar(
                    SnackBar(
                        content: Text(n == 0
                            ? 'Nothing to sync.'
                            : 'Synced $n record(s).')),
                  );
                },
              ),
            ]),
          ),
          const SizedBox(height: 22),
          _SectionHeader('Danger Zone'),
          const SizedBox(height: 10),
          Card(
            color: scheme.errorContainer.withValues(alpha: 0.25),
            child: Column(children: [
              ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.delete_sweep_outlined,
                      color: scheme.onErrorContainer, size: 20),
                ),
                title: Text('Clear All Check-ins',
                    style: TextStyle(color: scheme.error, fontWeight: FontWeight.w700)),
                subtitle: const Text(
                    'Permanently removes all check-in records for the active event.'),
                trailing: Icon(Icons.chevron_right, color: scheme.error),
                onTap: () async {
                  final ev = await ref.read(activeEventProvider.future);
                  if (ev == null || !context.mounted) return;
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Clear all check-ins?'),
                      content: Text(
                          'This will permanently delete all ${ev.name} attendance records. This cannot be undone.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel')),
                        FilledButton(
                          style: FilledButton.styleFrom(
                              backgroundColor: scheme.error),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Clear All'),
                        ),
                      ],
                    ),
                  );
                  if (ok != true || !context.mounted) return;
                  await ref
                      .read(checkInRepositoryProvider)
                      .deleteAllForEvent(ev.id);
                  ref.invalidate(dashboardStatsProvider);
                  ref.invalidate(checkInsForEventProvider(ev.id));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All check-ins cleared.')),
                  );
                },
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.logout_outlined,
                      color: scheme.onErrorContainer, size: 20),
                ),
                title: Text('Clear Active Event',
                    style: TextStyle(color: scheme.error, fontWeight: FontWeight.w700)),
                subtitle: const Text(
                    'Deselects the active event without deleting it.'),
                trailing: Icon(Icons.chevron_right, color: scheme.error),
                onTap: () async {
                  await ref.read(activeEventProvider.notifier).select(null);
                  ref.invalidate(eventsListProvider);
                  if (!context.mounted) return;
                  context.go('/setup');
                },
              ),
            ]),
          ),
          const SizedBox(height: 22),
          _SectionHeader('About'),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [scheme.primary, scheme.tertiary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.event_available_rounded,
                      size: 30, color: scheme.onPrimary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Smart Event Check-in',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        'v1.0.0  ·  Offline-first, Hive + Riverpod',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'QR & manual attendance with duplicate prevention, '
                        'capacity control and simulated cloud sync.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
    );
  }
}
