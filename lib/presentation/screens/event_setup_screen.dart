import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/event.dart';
import '../providers/active_event_notifier.dart';
import '../providers/checkins_provider.dart';
import '../providers/dashboard_stats_provider.dart';
import '../providers/dependencies.dart';
import '../providers/events_list_provider.dart';
import '../widgets/empty_state.dart';

class EventSetupScreen extends ConsumerStatefulWidget {
  const EventSetupScreen({super.key});

  @override
  ConsumerState<EventSetupScreen> createState() => _EventSetupScreenState();
}

class _EventSetupScreenState extends ConsumerState<EventSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController(text: '100');
  DateTime _start = DateTime.now().add(const Duration(hours: 1));
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _capacityCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null || !mounted) return;
    setState(() {
      _start = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _createEvent() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final cap = int.tryParse(_capacityCtrl.text.trim()) ?? 0;
      final created = await ref.read(eventRepositoryProvider).createEvent(
            name: _nameCtrl.text.trim(),
            startTime: _start,
            capacity: cap,
          );
      await ref.read(activeEventProvider.notifier).select(created);
      ref.invalidate(eventsListProvider);
      if (!mounted) return;
      _nameCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Created "${created.name}" and set as active.')),
      );
      context.go('/dashboard');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create event: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _activate(Event e) async {
    await ref.read(activeEventProvider.notifier).select(e);
    ref.invalidate(eventsListProvider);
    if (!mounted) return;
    context.go('/dashboard');
  }

  Future<void> _delete(Event e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text('Remove "${e.name}" and all its check-in records?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(checkInRepositoryProvider).deleteAllForEvent(e.id);
    await ref.read(eventRepositoryProvider).deleteEvent(e.id);
    final activeId = ref.read(localDataSourceProvider).getActiveEventId();
    if (activeId == e.id) {
      await ref.read(activeEventProvider.notifier).select(null);
    }
    ref.invalidate(eventsListProvider);
    ref.invalidate(activeEventProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${e.name}".')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(eventsListProvider);
    final activeAsync = ref.watch(activeEventProvider);
    final activeId = activeAsync.valueOrNull?.id;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Setup'),
        actions: [
          if (activeId != null)
            TextButton.icon(
              onPressed: () => context.go('/dashboard'),
              icon: const Icon(Icons.dashboard_outlined, size: 18),
              label: const Text('Dashboard'),
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final form = _buildForm(context, scheme);
          final list = _buildEventList(context, eventsAsync, activeId, scheme);
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    flex: 5,
                    child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20), child: form)),
                VerticalDivider(
                    width: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.4)),
                Expanded(flex: 6, child: list),
              ],
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              form,
              const SizedBox(height: 24),
              Text('Your Events',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              SizedBox(height: 440, child: list),
            ],
          );
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context, ColorScheme scheme) {
    final df = DateFormat('EEE, d MMM yyyy • hh:mm a');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Create New Event',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Event Name',
                  hintText: 'e.g. TechConf 2025',
                  prefixIcon: Icon(Icons.event_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _capacityCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Max Capacity',
                  prefixIcon: Icon(Icons.groups_2_outlined),
                  helperText: 'Use 0 for unlimited.',
                ),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n < 0) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickStart,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: scheme.outline.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.schedule_outlined,
                          color: scheme.primary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Start Date & Time',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                        color: scheme.onSurfaceVariant)),
                            const SizedBox(height: 2),
                            Text(df.format(_start),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      Icon(Icons.edit_calendar_outlined,
                          color: scheme.primary, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _saving ? null : _createEvent,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.rocket_launch_outlined),
                label: Text(_saving ? 'Creating…' : 'Create & Open Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventList(BuildContext context, AsyncValue<List<Event>> eventsAsync,
      String? activeId, ColorScheme scheme) {
    final df = DateFormat('d MMM yyyy, hh:mm a');
    return eventsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
          title: 'Could not load events',
          message: e.toString(),
          icon: Icons.error_outline),
      data: (events) {
        if (events.isEmpty) {
          return const EmptyState(
            title: 'No Events Yet',
            message: 'Create your first event using the form.',
            icon: Icons.event_note_outlined,
          );
        }
        events.sort((a, b) => b.startTime.compareTo(a.startTime));
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: events.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final e = events[i];
            final isActive = e.id == activeId;
            return Card(
              color: isActive
                  ? scheme.primaryContainer.withValues(alpha: 0.5)
                  : null,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.primary.withValues(alpha: 0.15),
                  child: Text(
                    e.name.isNotEmpty
                        ? e.name.characters.first.toUpperCase()
                        : '?',
                    style: TextStyle(
                        color: scheme.primary, fontWeight: FontWeight.w800),
                  ),
                ),
                title: Row(children: [
                  Flexible(
                      child: Text(e.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                          overflow: TextOverflow.ellipsis)),
                  if (isActive) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text('ACTIVE',
                          style: TextStyle(
                              color: scheme.onPrimary,
                              fontSize: 9,
                              fontWeight: FontWeight.w800)),
                    ),
                  ],
                ]),
                subtitle: Text(
                  '${df.format(e.startTime.toLocal())}  ·  Cap ${e.capacity == 0 ? "Unlimited" : e.capacity}',
                ),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                    tooltip: 'Set active',
                    onPressed: () => _activate(e),
                    icon: Icon(Icons.play_arrow_rounded, color: scheme.primary),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    onPressed: () => _delete(e),
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                  ),
                ]),
              ),
            );
          },
        );
      },
    );
  }
}
