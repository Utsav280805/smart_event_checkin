import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/checkin_log.dart';
import 'dependencies.dart';

final checkInsForEventProvider =
    FutureProvider.family<List<CheckInLog>, String>((ref, eventId) {
  return ref.watch(checkInRepositoryProvider).getCheckInsForEvent(eventId);
});
