import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/active_event_notifier.dart';
import '../providers/dashboard_stats_provider.dart';
import '../utils/check_in_flow.dart';
import '../widgets/checkin_success_overlay.dart';
import '../widgets/empty_state.dart';
import '../widgets/event_capacity_bar.dart';

class ManualCheckInScreen extends ConsumerStatefulWidget {
  const ManualCheckInScreen({super.key});

  @override
  ConsumerState<ManualCheckInScreen> createState() =>
      _ManualCheckInScreenState();
}

class _ManualCheckInScreenState extends ConsumerState<ManualCheckInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _idFocus = FocusNode();
  bool _busy = false;

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    _idFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final event = await ref.read(activeEventProvider.future);
    if (!mounted) return;
    if (event == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No active event — set one in Event setup.')),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final name = _nameCtrl.text.trim();
      final ok = await performCheckIn(
        ref: ref,
        context: context,
        event: event,
        participantId: _idCtrl.text,
        participantName: name,
      );
      if (ok && mounted) {
        ref.invalidate(dashboardStatsProvider);
        final displayName =
            name.isEmpty ? _idCtrl.text.trim() : name;
        _idCtrl.clear();
        _nameCtrl.clear();
        await CheckInSuccessOverlay.show(context, displayName);
        if (mounted) _idFocus.requestFocus();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(activeEventProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Manual Check-in')),
      body: eventAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          title: 'Could not load active event',
          message: e.toString(),
          icon: Icons.error_outline,
        ),
        data: (event) {
          if (event == null) {
            return EmptyState(
              title: 'No Active Event',
              message: 'Select an event before checking people in.',
              icon: Icons.event_busy_outlined,
              action: FilledButton(
                onPressed: () => context.go('/setup'),
                child: const Text('Event Setup'),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Event header
                Card(
                  color: scheme.primaryContainer.withValues(alpha: 0.4),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Icon(Icons.event_outlined,
                          color: scheme.onPrimaryContainer, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(event.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800)),
                            if (event.capacity > 0)
                              Text(
                                  'Capacity: ${event.capacity}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: scheme.onSecondaryContainer)),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                // Capacity bar
                if (event.capacity > 0)
                  _LiveCapacityBar(eventId: event.id, capacity: event.capacity),
                const SizedBox(height: 20),
                // Form
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        focusNode: _idFocus,
                        controller: _idCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Participant ID *',
                          hintText: 'e.g. P001, EMP123',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameCtrl,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(
                          labelText: 'Full Name (optional)',
                          hintText: 'e.g. Ada Lovelace',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _busy ? null : _submit,
                        icon: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2))
                            : const Icon(Icons.check_circle_outline_rounded),
                        label: Text(_busy ? 'Processing…' : 'Check In'),
                      ),
                    ],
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

/// Live capacity bar that re-reads from provider.
class _LiveCapacityBar extends ConsumerWidget {
  const _LiveCapacityBar({required this.eventId, required this.capacity});
  final String eventId;
  final int capacity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final checkedIn = statsAsync.valueOrNull?.checkedIn ?? 0;
    return EventCapacityBar(checkedIn: checkedIn, capacity: capacity);
  }
}
