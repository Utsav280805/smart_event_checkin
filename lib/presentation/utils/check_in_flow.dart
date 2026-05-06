import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/event.dart';
import '../providers/checkins_provider.dart';
import '../providers/dashboard_stats_provider.dart';
import '../providers/dependencies.dart';

Future<bool> performCheckIn({
  required WidgetRef ref,
  required BuildContext context,
  required Event event,
  required String participantId,
  required String participantName,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final id = participantId.trim();
  final name = participantName.trim();

  if (id.isEmpty) {
    messenger?.showSnackBar(
      const SnackBar(content: Text('Participant ID is required.')),
    );
    return false;
  }

  final repo = ref.read(checkInRepositoryProvider);

  if (await repo.isDuplicate(eventId: event.id, participantId: id)) {
    messenger?.showSnackBar(
      const SnackBar(content: Text('Duplicate check-in — participant already recorded.')),
    );
    return false;
  }

  final count = await repo.checkedInCount(event.id);
  if (event.capacity > 0 && count >= event.capacity) {
    messenger?.showSnackBar(
      const SnackBar(content: Text('Capacity reached — cannot check in more attendees.')),
    );
    return false;
  }

  await repo.addCheckIn(
    eventId: event.id,
    participantId: id,
    participantName: name.isEmpty ? id : name,
  );

  ref.invalidate(checkInsForEventProvider(event.id));
  ref.invalidate(dashboardStatsProvider);

  messenger?.showSnackBar(
    SnackBar(
      content: Text(name.isEmpty ? 'Checked in $id' : 'Checked in $name ($id)'),
    ),
  );
  return true;
}
