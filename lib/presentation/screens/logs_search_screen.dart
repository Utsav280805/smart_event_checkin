import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/checkin_log.dart';
import '../providers/active_event_notifier.dart';
import '../providers/checkins_provider.dart';
import '../widgets/empty_state.dart';

class LogsSearchScreen extends ConsumerStatefulWidget {
  const LogsSearchScreen({super.key});

  @override
  ConsumerState<LogsSearchScreen> createState() => _LogsSearchScreenState();
}

class _LogsSearchScreenState extends ConsumerState<LogsSearchScreen> {
  final _queryNotifier = ValueNotifier<String>('');
  final _queryCtrl = TextEditingController();

  @override
  void dispose() {
    _queryNotifier.dispose();
    _queryCtrl.dispose();
    super.dispose();
  }

  List<CheckInLog> _filter(List<CheckInLog> items, String q) {
    final t = q.trim().toLowerCase();
    if (t.isEmpty) return items;
    return items.where((c) {
      return c.participantId.toLowerCase().contains(t) ||
          c.participantName.toLowerCase().contains(t);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(activeEventProvider);
    final df = DateFormat('d MMM yyyy, hh:mm a');
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Logs')),
      body: eventAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          title: 'Could not load active event',
          message: e.toString(),
          icon: Icons.error_outline,
        ),
        data: (event) {
          if (event == null) {
            return const EmptyState(
              title: 'No Active Event',
              message: 'Select an event to browse check-ins.',
              icon: Icons.event_busy_outlined,
            );
          }

          final logsAsync = ref.watch(checkInsForEventProvider(event.id));

          return Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _queryCtrl,
                  onChanged: (v) => _queryNotifier.value = v,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search by ID or name…',
                    suffixIcon: ValueListenableBuilder<String>(
                      valueListenable: _queryNotifier,
                      builder: (context, q, _) => q.isEmpty
                          ? const SizedBox.shrink()
                          : IconButton(
                              onPressed: () {
                                _queryCtrl.clear();
                                _queryNotifier.value = '';
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
              ),
              // Count badge
              logsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (logs) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    Icon(Icons.check_circle_outline,
                        size: 14, color: scheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      '${logs.length} total check-in${logs.length == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: logsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => EmptyState(
                    title: 'Could not load logs',
                    message: e.toString(),
                    icon: Icons.error_outline,
                  ),
                  data: (logs) => ValueListenableBuilder<String>(
                    valueListenable: _queryNotifier,
                    builder: (context, query, _) {
                      final filtered = _filter(logs, query);
                      if (filtered.isEmpty) {
                        return EmptyState(
                          title: logs.isEmpty ? 'No Check-ins Yet' : 'No Matches',
                          message: logs.isEmpty
                              ? 'Use QR or manual check-in to record attendance.'
                              : 'Try a different search query.',
                          icon: logs.isEmpty
                              ? Icons.inbox_outlined
                              : Icons.search_off_outlined,
                        );
                      }
                      return RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(checkInsForEventProvider(event.id));
                          await ref
                              .read(checkInsForEventProvider(event.id).future);
                        },
                        child: ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              Divider(height: 1, indent: 72,
                                  color: scheme.outlineVariant
                                      .withValues(alpha: 0.5)),
                          itemBuilder: (context, i) {
                            final c = filtered[i];
                            final synced = c.synced;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: synced
                                    ? scheme.primaryContainer
                                    : scheme.surfaceContainerHighest,
                                child: Text(
                                  c.participantName.isNotEmpty
                                      ? c.participantName.characters.first
                                          .toUpperCase()
                                      : c.participantId.characters.first
                                          .toUpperCase(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: synced
                                        ? scheme.onPrimaryContainer
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              title: Text(
                                c.participantName.isEmpty
                                    ? c.participantId
                                    : '${c.participantName} (${c.participantId})',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(df.format(c.timestamp.toLocal())),
                              trailing: Tooltip(
                                message: synced ? 'Synced' : 'Pending sync',
                                child: Icon(
                                  synced
                                      ? Icons.cloud_done_outlined
                                      : Icons.cloud_queue_outlined,
                                  color: synced
                                      ? scheme.primary
                                      : scheme.outline,
                                  size: 20,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
