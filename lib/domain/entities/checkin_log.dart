import 'package:equatable/equatable.dart';

class CheckInLog extends Equatable {
  final String id;
  final String participantId;
  final String participantName;
  final DateTime timestamp;
  final bool synced;
  final String eventId;

  const CheckInLog({
    required this.id,
    required this.participantId,
    required this.participantName,
    required this.timestamp,
    this.synced = false,
    required this.eventId,
  });

  CheckInLog copyWith({
    String? id,
    String? participantId,
    String? participantName,
    DateTime? timestamp,
    bool? synced,
    String? eventId,
  }) {
    return CheckInLog(
      id: id ?? this.id,
      participantId: participantId ?? this.participantId,
      participantName: participantName ?? this.participantName,
      timestamp: timestamp ?? this.timestamp,
      synced: synced ?? this.synced,
      eventId: eventId ?? this.eventId,
    );
  }

  @override
  List<Object?> get props =>
      [id, participantId, participantName, timestamp, synced, eventId];
}
