import 'package:uuid/uuid.dart';

import '../../domain/entities/event.dart';
import '../../domain/repositories/checkin_repository.dart';
import '../../domain/repositories/event_repository.dart';

class DemoDataService {
  DemoDataService(this._events, this._checkIns);

  final EventRepository _events;
  final CheckInRepository _checkIns;
  final _uuid = const Uuid();

  Future<Event> seed({int attendeeCount = 18}) async {
    final event = await _events.createEvent(
      name: 'Demo Event',
      startTime: DateTime.now().add(const Duration(hours: 2)),
      capacity: 120,
    );

    for (var i = 1; i <= attendeeCount; i++) {
      await _checkIns.addCheckIn(
        eventId: event.id,
        participantId: 'P${i.toString().padLeft(3, '0')}',
        participantName: 'Attendee $i',
      );
    }

    // Mark a few as synced to visualize mixed states.
    final logs = await _checkIns.getCheckInsForEvent(event.id);
    for (final l in logs.take(6)) {
      await _checkIns.markSynced(l.id);
    }

    // Add a couple "random" ones.
    for (var j = 0; j < 2; j++) {
      final pid = _uuid.v4().split('-').first.toUpperCase();
      await _checkIns.addCheckIn(
        eventId: event.id,
        participantId: pid,
        participantName: 'Walk-in $pid',
      );
    }

    return event;
  }
}

