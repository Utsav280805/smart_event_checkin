import 'package:uuid/uuid.dart';

import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/event_model.dart';

class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl(this.local);

  final LocalDataSource local;
  final _uuid = const Uuid();

  @override
  Future<List<Event>> getEvents() async {
    final box = local.getEventBox();
    return box.values
        .map(
          (e) => Event(
            id: e.id,
            name: e.name,
            startTime: e.startTime,
            capacity: e.capacity,
          ),
        )
        .toList();
  }

  @override
  Future<Event?> getEventById(String id) async {
    final model = local.getEventBox().get(id);
    if (model == null) return null;
    return Event(
      id: model.id,
      name: model.name,
      startTime: model.startTime,
      capacity: model.capacity,
    );
  }

  @override
  Future<Event> createEvent({
    required String name,
    required DateTime startTime,
    required int capacity,
  }) async {
    final id = _uuid.v4();
    final model = EventModel(
      id: id,
      name: name,
      startTime: startTime,
      capacity: capacity,
    );
    await local.getEventBox().put(id, model);
    return Event(
      id: id,
      name: name,
      startTime: startTime,
      capacity: capacity,
    );
  }

  @override
  Future<void> updateEvent(Event updated) async {
    final model = EventModel(
      id: updated.id,
      name: updated.name,
      startTime: updated.startTime,
      capacity: updated.capacity,
    );
    await local.getEventBox().put(updated.id, model);
  }

  @override
  Future<void> deleteEvent(String id) async {
    await local.getEventBox().delete(id);
  }
}
