import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/active_event_notifier.dart';
import '../providers/checkins_provider.dart';
import '../providers/dashboard_stats_provider.dart';
import '../providers/dependencies.dart';

/// Triggers a simulated sync whenever connectivity returns to "online".
class ConnectivitySyncListener extends ConsumerStatefulWidget {
  const ConnectivitySyncListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ConnectivitySyncListener> createState() =>
      _ConnectivitySyncListenerState();
}

class _ConnectivitySyncListenerState
    extends ConsumerState<ConnectivitySyncListener> {
  StreamSubscription<List<ConnectivityResult>>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = Connectivity().onConnectivityChanged.listen(_onConnectivity);
  }

  Future<void> _onConnectivity(List<ConnectivityResult> results) async {
    final online = !results.contains(ConnectivityResult.none) &&
        results.isNotEmpty;
    if (!online || !mounted) return;

    final event = await ref.read(activeEventProvider.future);
    if (event == null || !mounted) return;

    final n = await ref.read(syncServiceProvider).syncEvent(event.id);
    if (!mounted || n <= 0) return;

    ref.invalidate(checkInsForEventProvider(event.id));
    ref.invalidate(dashboardStatsProvider);

    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(
      SnackBar(
        content: Text('Back online — synced $n record(s).'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
