import '../entities/event.dart';

abstract class EventRepository {
  Future<List<Event>> getEvents();
  Future<Event?> getEventById(String id);
  Future<Event> createEvent({
    required String name,
    required DateTime startTime,
    required int capacity,
  });
  Future<void> updateEvent(Event updated);
  Future<void> deleteEvent(String id);
}
