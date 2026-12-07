import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/models/pickup_schedule.dart';
import '../domain/models/truck_model.dart';
import 'schedule_repository.dart';
import 'truck_repository.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (_) => ScheduleRepository(),
);

final allSchedulesProvider = StreamProvider<List<PickupSchedule>>((ref) {
  return ref.watch(scheduleRepositoryProvider).watchAll();
});

final userScheduleProvider = StreamProvider<PickupSchedule?>((ref) async* {
  final userAsync = ref.watch(currentAppUserProvider);
  final user = userAsync.value;
  if (user == null || (user.sector ?? '').isEmpty) {
    yield null;
    return;
  }
  yield* ref.watch(scheduleRepositoryProvider).watchForSector(user.sector!);
});

final truckProvider = StreamProvider.family<TruckLocation?, String>((ref, concessionaire) {
  return TruckRepository().watchTruck(concessionaire);
});
