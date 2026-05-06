import 'package:equatable/equatable.dart';

class Event extends Equatable {
  final String id;
  final String name;
  final DateTime startTime;
  final int capacity;

  const Event({
    required this.id,
    required this.name,
    required this.startTime,
    required this.capacity,
  });

  Event copyWith({String? id, String? name, DateTime? startTime, int? capacity}) {
    return Event(
      id: id ?? this.id,
      name: name ?? this.name,
      startTime: startTime ?? this.startTime,
      capacity: capacity ?? this.capacity,
    );
  }

  @override
  List<Object?> get props => [id, name, startTime, capacity];
}
