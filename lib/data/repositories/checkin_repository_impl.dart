import 'package:uuid/uuid.dart';

import '../../domain/entities/checkin_log.dart';
import '../../domain/repositories/checkin_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/checkin_model.dart';

class CheckInRepositoryImpl implements CheckInRepository {
  CheckInRepositoryImpl(this.local);

  final LocalDataSource local;
  final _uuid = const Uuid();

  @override
  Future<CheckInLog> addCheckIn({
    required String eventId,
    required String participantId,
    required String participantName,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final model = CheckInModel(
      id: id,
      participantId: participantId.trim(),
      participantName: participantName.trim(),
      timestamp: now,
      synced: false,
      eventId: eventId,
    );
    await local.getCheckInBox().put(id, model);
    return CheckInLog(
      id: id,
      participantId: model.participantId,
      participantName: model.participantName,
      timestamp: now,
      synced: false,
      eventId: eventId,
    );
  }

  @override
  Future<List<CheckInLog>> getCheckInsForEvent(String eventId) async {
    final box = local.getCheckInBox();
    return box.values
        .where((c) => c.eventId == eventId)
        .map(_toEntity)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  @override
  Future<List<CheckInLog>> getUnsyncedForEvent(String eventId) async {
    final all = await getCheckInsForEvent(eventId);
    return all.where((c) => !c.synced).toList();
  }

  @override
  Future<void> markSynced(String id) async {
    final box = local.getCheckInBox();
    final model = box.get(id);
    if (model != null) {
      model.synced = true;
      await model.save();
    }
  }

  @override
  Future<bool> isDuplicate({
    required String eventId,
    required String participantId,
  }) async {
    final pid = participantId.trim();
    if (pid.isEmpty) return false;
    return local
        .getCheckInBox()
        .values
        .any((c) => c.eventId == eventId && c.participantId == pid);
  }

  @override
  Future<int> checkedInCount(String eventId) async {
    return local
        .getCheckInBox()
        .values
        .where((c) => c.eventId == eventId)
        .length;
  }

  @override
  Future<void> deleteAllForEvent(String eventId) async {
    final box = local.getCheckInBox();
    final keys = box.keys
        .where((k) => box.get(k)?.eventId == eventId)
        .toList(growable: false);
    for (final k in keys) {
      await box.delete(k);
    }
  }

  CheckInLog _toEntity(CheckInModel c) {
    return CheckInLog(
      id: c.id,
      participantId: c.participantId,
      participantName: c.participantName,
      timestamp: c.timestamp,
      synced: c.synced,
      eventId: c.eventId,
    );
  }
}
