import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/crowd_status.dart';
import '../view_models/dashboard_stats.dart';
import 'active_event_notifier.dart';
import 'dependencies.dart';

final dashboardStatsProvider =
    FutureProvider.autoDispose<DashboardStats?>((ref) async {
  final event = await ref.watch(activeEventProvider.future);
  if (event == null) return null;

  final repo = ref.watch(checkInRepositoryProvider);
  final count = await repo.checkedInCount(event.id);
  final unsynced = (await repo.getUnsyncedForEvent(event.id)).length;

  return DashboardStats(
    event: event,
    checkedIn: count,
    unsynced: unsynced,
    crowd: crowdStatusFor(checkedIn: count, capacity: event.capacity),
  );
});
