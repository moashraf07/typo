import 'package:get_it/get_it.dart';
import '../data/repositories/booking_repository.dart';
import '../presentation/cubit/booking_cubit.dart';

void initBookingDependencies() {
  final sl = GetIt.instance;

  // Repository
  sl.registerLazySingleton(() => BookingRepository(dio: sl()));

  // Cubit
  sl.registerFactory(() => BookingCubit(sl()));
}