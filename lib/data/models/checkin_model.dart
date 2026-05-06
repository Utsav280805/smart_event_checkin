import 'package:hive/hive.dart';

part 'checkin_model.g.dart';

@HiveType(typeId: 1)
class CheckInModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String participantId;

  @HiveField(2)
  String participantName;

  @HiveField(3)
  DateTime timestamp;

  @HiveField(4)
  bool synced;

  /// Associates a check-in with an event (required for capacity & duplicate rules).
  @HiveField(5)
  String eventId;

  CheckInModel({
    required this.id,
    required this.participantId,
    required this.participantName,
    required this.timestamp,
    this.synced = false,
    required this.eventId,
  });
}
