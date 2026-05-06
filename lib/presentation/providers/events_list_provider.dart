import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/event.dart';
import 'dependencies.dart';

final eventsListProvider = FutureProvider.autoDispose<List<Event>>((ref) {
  return ref.watch(eventRepositoryProvider).getEvents();
});
