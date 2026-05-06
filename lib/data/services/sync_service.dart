import 'dart:async';

import '../../domain/repositories/checkin_repository.dart';

/// Simulates pushing unsynced check-ins to a backend when online.
///
/// Conflict handling: local records are authoritative for this demo; we only
/// flip the `synced` flag after a successful simulated upload.
class SyncService {
  SyncService(this._checkIns);

  final CheckInRepository _checkIns;

  /// Returns how many records were marked synced.
  Future<int> syncEvent(String eventId) async {
    final pending = await _checkIns.getUnsyncedForEvent(eventId);
    if (pending.isEmpty) return 0;

    // Simulate network + server processing.
    await Future<void>.delayed(const Duration(milliseconds: 600));

    for (final log in pending) {
      await _checkIns.markSynced(log.id);
    }
    return pending.length;
  }
}
