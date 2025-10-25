import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/widgets.dart';
import 'package:real_state_app/core/api/api_constants.dart';
import 'package:real_state_app/core/localization/cubit/locale_cubit.dart';
import 'package:real_state_app/core/localization/language_service.dart';
import 'package:real_state_app/core/theming/cubit/theme_cubit.dart';
import 'package:real_state_app/core/theming/theme_service.dart';
import 'package:real_state_app/features/booking/data/repositories/booking_repository.dart';
import 'package:real_state_app/features/category/cubit/category_cubit.dart';
import 'package:real_state_app/features/category/data/repositories/category_repository.dart';
import 'package:real_state_app/features/chat/data/repositories/chat_repository.dart';
import 'package:real_state_app/features/chat/services/chat_service.dart';
import 'package:real_state_app/features/favourites/cubit/favorites_cubit.dart';
import 'package:real_state_app/features/favourites/service/favorite_service.dart';
import 'package:real_state_app/features/favourites/service/favorites_repository.dart';
import 'package:real_state_app/features/home/cubit/project_cubit.dart';
import 'package:real_state_app/features/home/data/repositories/project_repository.dart';
import 'package:real_state_app/features/my_booking/cubit/booking_cubit.dart';
import 'package:real_state_app/features/my_booking/service/booking_service.dart';
import 'package:real_state_app/features/my_previous%D9%80work/cubit/previous_works_cubit.dart';
import 'package:real_state_app/features/my_previous%D9%80work/data/repos/previous_works_repository.dart';
import 'package:real_state_app/features/my_projects/cubit/projects_cubit.dart';
import 'package:real_state_app/features/my_projects/service/project_service.dart';
import 'package:real_state_app/features/profile/cubit/profile_cubit.dart';
import 'package:real_state_app/features/profile/service/profile_service.dart';
import 'package:real_state_app/features/search/cubit/search_cubit.dart';
import 'package:real_state_app/features/home/cubit/slider_cubit.dart';
import 'package:real_state_app/features/home/data/repositories/slider_repo.dart';
import '../api/connection_interceptor.dart';
import '../helpers/shared_preferences_helper.dart';
import '../../features/chat/cubit/chat_cubit.dart';

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../api/api_service.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/login/cubit/login_cubit.dart';
import '../../features/auth/sign_up/cubit/signup_cubit.dart';
import '../../features/auth/sign_up/data/repos/signup_repository.dart';
import '../../features/auth/forgot_password/data/repos/reset_pass_repo.dart';
import '../../features/auth/verity_otp/data/repositories/verify_otp_repository.dart';
import '../../features/auth/verity_otp/data/cubit/verify_otp_cubit.dart';
import '../../features/auth/forgot_password/cubit/forgot_password_cubit.dart';

final getIt = GetIt.instance;

// Create a function to setup the authenticated Dio instance
Future<Dio> _createAuthenticatedDio() async {
  final token = await SharedPreferencesHelper.getToken();
  final dio = Dio(BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 60),
    sendTimeout: const Duration(seconds: 60),
    validateStatus: (status) => true,
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    },
  ));

  dio.interceptors.add(ConnectionInterceptor());
  dio.interceptors.add(
    RetryInterceptor(
      dio: dio,
      logPrint: print,
      retries: 3,
      retryDelays: const [
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 3),
      ],
    ),
  );

  dio.interceptors.add(LogInterceptor(
    request: true,
    requestHeader: true,
    requestBody: true,
    responseHeader: true,
    responseBody: true,
    error: true,
  ));

  return dio;
}

// Create a function to get the current user ID
Future<int> _getCurrentUserId() async {
  final userData = await SharedPreferencesHelper.getUserData();
  if (userData == null) {
    throw Exception('User data not found. Please log in again.');
  }
  return userData['id'] ?? 0;
}

// Function to update chat dependencies after login
Future<void> updateChatDependencies() async {
  try {
    debugPrint('[DI] Updating chat dependencies...');
    
    // Unregister in reverse order
    if (getIt.isRegistered<ChatCubit>()) {
      getIt.unregister<ChatCubit>();
    }
    if (getIt.isRegistered<ChatService>()) {
      getIt.unregister<ChatService>();
    }
    if (getIt.isRegistered<ChatRepository>()) {
      getIt.unregister<ChatRepository>();
    }

    final dio = await _createAuthenticatedDio();
    final currentUserId = await _getCurrentUserId();
    
    debugPrint('[DI] Registering chat dependencies with userId: $currentUserId');
    
    // Register with factory functions
    getIt.registerLazySingleton<ChatRepository>(() {
      debugPrint('[DI] Creating ChatRepository');
      return ChatRepository(dio: dio, currentUserId: currentUserId);
    });
    
    getIt.registerLazySingleton<ChatService>(() {
      debugPrint('[DI] Creating ChatService');
      final repo = getIt<ChatRepository>();
      debugPrint('[DI] Got repository: ${repo != null}');
      return ChatService(repo);
    });
    
    getIt.registerFactory(() {
      debugPrint('[DI] Creating ChatCubit');
      return ChatCubit(getIt<ChatService>());
    });

    debugPrint('[DI] Chat dependencies updated successfully');
  } catch (e) {
    debugPrint('[DI] Failed to initialize chat service: $e');
    throw Exception('Failed to initialize chat service. Please try again.');
  }
}

Future<void> setupDependencies() async {
  // Core
  getIt.registerLazySingleton(() => http.Client());
  getIt.registerLazySingleton(() => ApiService(client: getIt()));

  // Dio instance
  final dio = await _createAuthenticatedDio();
  getIt.registerLazySingleton(() => dio);

  // Repositories
  getIt.registerLazySingleton(() => AuthRepository(apiService: getIt()));
  getIt.registerLazySingleton(() => SignupRepository(client: getIt()));
  getIt.registerLazySingleton(() => ResetPasswordRepository(dio: getIt()));
  getIt.registerLazySingleton(() => VerifyOtpRepository(client: getIt()));
  getIt.registerLazySingleton(() => PreviousWorksRepository(dio: getIt()));
  getIt.registerLazySingleton(() => CategoryRepository(dio: getIt()));
  // Slider repository for home sliders
  getIt.registerLazySingleton(() => SliderRepository(dio: getIt()));
  getIt.registerLazySingleton<ProjectRepository>(() => ProjectRepository(dio: getIt()));
  getIt.registerLazySingleton(() => BookingRepository(dio: getIt()));

  // Services
  try {
    getIt.registerLazySingleton<BookingService>(() => BookingService(dio));
    getIt.registerLazySingleton<ProfileService>(() => ProfileService());
    getIt.registerLazySingleton<ProjectService>(() => ProjectService(dio));
    getIt.registerLazySingleton<ThemeService>(() => ThemeService());
    getIt.registerLazySingleton<LanguageService>(() => LanguageService());

    final currentUserId = await _getCurrentUserId();
    debugPrint('[DI] Registering chat dependencies with userId: $currentUserId');
    
    // Register repositories
    getIt.registerLazySingleton<ChatRepository>(() {
      debugPrint('[DI] Creating ChatRepository');
      return ChatRepository(dio: dio, currentUserId: currentUserId);
    });
    
    // Register services
    getIt.registerLazySingleton<ChatService>(() {
      debugPrint('[DI] Creating ChatService');
      final repo = getIt<ChatRepository>();
      debugPrint('[DI] Got repository: ${repo != null}');
      return ChatService(repo);
    });

    final favoriteService = FavoriteService();
    getIt.registerSingleton<FavoriteService>(favoriteService);
  // New API-backed favorites repository
  getIt.registerLazySingleton(() => FavoritesRepository(dio: dio));

  } catch (e) {
    print('Failed to initialize services: $e');
  }

  // Cubits
  getIt.registerFactory<LoginCubit>(() => LoginCubit(authRepository: getIt()));
  getIt.registerFactory<BookingCubit>(() => BookingCubit(getIt<BookingService>()));
  getIt.registerFactory<ProfileCubit>(() => ProfileCubit(getIt<ProfileService>()));
  getIt.registerFactory<SignupCubit>(() => SignupCubit(SignupRepository(client: getIt())));
  getIt.registerFactory(() => ResetPasswordCubit(getIt<ResetPasswordRepository>()));
  getIt.registerFactory(() => VerifyOtpCubit(repository: getIt()));
  getIt.registerFactory(() => PreviousWorksCubit(getIt()));
  getIt.registerFactory(() => CategoryCubit(getIt()));
  getIt.registerFactory<ProjectCubit>(() => ProjectCubit(getIt<ProjectRepository>()));
  getIt.registerFactory<ProjectsCubit>(() => ProjectsCubit(getIt<ProjectService>()));
  getIt.registerFactory(() => ChatCubit(getIt<ChatService>()));
  // Slider cubit for homepage banners
  getIt.registerFactory<SliderCubit>(() => SliderCubit(repository: getIt<SliderRepository>()));

  // ✅ Use new MapSearchCubit (no MapSearchService anymore)
  // getIt.registerFactory<MapSearchCubit>(() => MapSearchCubit());

  getIt.registerFactory<ThemeCubit>(() => ThemeCubit(getIt<ThemeService>()));
  getIt.registerFactory<LocaleCubit>(() => LocaleCubit());

  // Register FavoritesCubit that uses the API-backed FavoritesRepository
  getIt.registerFactory<FavoritesCubit>(() => FavoritesCubit(repository: getIt<FavoritesRepository>()));
}
