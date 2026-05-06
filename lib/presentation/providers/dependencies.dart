import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/local_data_source.dart';
import '../../data/repositories/checkin_repository_impl.dart';
import '../../data/repositories/event_repository_impl.dart';
import '../../data/services/demo_data_service.dart';
import '../../data/services/sync_service.dart';
import '../../domain/repositories/checkin_repository.dart';
import '../../domain/repositories/event_repository.dart';

/// Overridden in [main] after Hive init.
final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  throw UnimplementedError('Override localDataSourceProvider in ProviderScope');
});

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepositoryImpl(ref.watch(localDataSourceProvider));
});

final checkInRepositoryProvider = Provider<CheckInRepository>((ref) {
  return CheckInRepositoryImpl(ref.watch(localDataSourceProvider));
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(ref.watch(checkInRepositoryProvider));
});

final demoDataServiceProvider = Provider<DemoDataService>((ref) {
  return DemoDataService(
    ref.watch(eventRepositoryProvider),
    ref.watch(checkInRepositoryProvider),
  );
});
