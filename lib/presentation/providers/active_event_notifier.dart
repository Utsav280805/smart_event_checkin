import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/event.dart';
import 'dependencies.dart';

class ActiveEventNotifier extends AsyncNotifier<Event?> {
  @override
  Future<Event?> build() async {
    final local = ref.watch(localDataSourceProvider);
    final id = local.getActiveEventId();
    if (id == null) return null;
    final event = await ref.watch(eventRepositoryProvider).getEventById(id);
    if (event == null) {
      // Stale pointer (e.g. event deleted) — clear persisted selection.
      await local.setActiveEventId(null);
    }
    return event;
  }

  Future<void> select(Event? event) async {
    final local = ref.read(localDataSourceProvider);
    if (event == null) {
      await local.setActiveEventId(null);
    } else {
      await local.setActiveEventId(event.id);
    }
    ref.invalidateSelf();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

final activeEventProvider =
    AsyncNotifierProvider<ActiveEventNotifier, Event?>(ActiveEventNotifier.new);
