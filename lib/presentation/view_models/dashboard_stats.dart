import '../../core/crowd_status.dart';
import '../../domain/entities/event.dart';

class DashboardStats {
  const DashboardStats({
    required this.event,
    required this.checkedIn,
    required this.unsynced,
    required this.crowd,
  });

  final Event event;
  final int checkedIn;
  final int unsynced;
  final CrowdStatus crowd;

  int get capacity => event.capacity;

  double get fillRatio =>
      event.capacity <= 0 ? 0 : (checkedIn / event.capacity).clamp(0.0, 1.0);

  int get remaining => (event.capacity - checkedIn).clamp(0, event.capacity);
}
