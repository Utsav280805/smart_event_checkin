import '../entities/checkin_log.dart';

abstract class CheckInRepository {
  Future<CheckInLog> addCheckIn({
    required String eventId,
    required String participantId,
    required String participantName,
  });

  Future<List<CheckInLog>> getCheckInsForEvent(String eventId);

  Future<List<CheckInLog>> getUnsyncedForEvent(String eventId);

  Future<void> markSynced(String id);

  Future<bool> isDuplicate({
    required String eventId,
    required String participantId,
  });

  Future<int> checkedInCount(String eventId);

  Future<void> deleteAllForEvent(String eventId);
}
