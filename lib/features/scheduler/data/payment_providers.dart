import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/models/payment_model.dart';
import '../domain/models/special_pickup_model.dart';
import 'payment_repository.dart';
import 'special_pickup_repository.dart';
import 'user_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (_) => PaymentRepository(),
);

final userRepositoryProvider = Provider<UserRepository>(
  (_) => UserRepository(),
);

final paymentsProvider = StreamProvider<List<Payment>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(paymentRepositoryProvider).watchPayments(user.uid);
});

final specialPickupRepositoryProvider = Provider<SpecialPickupRepository>(
  (_) => SpecialPickupRepository(),
);

final specialPickupsProvider = StreamProvider<List<SpecialPickup>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(specialPickupRepositoryProvider).watchAll(user.uid);
});
