import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/di/dependency_injection.dart';
import 'package:real_state_app/core/helpers/shared_preferences_helper.dart';
import 'package:real_state_app/core/localization/cubit/locale_cubit.dart';
import 'package:real_state_app/core/routing/app_router.dart';
import 'package:real_state_app/core/routing/routes.dart';
import 'package:real_state_app/core/theming/cubit/theme_cubit.dart';
import 'package:real_state_app/core/theming/theme_service.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/verify_otp_cubit.dart';
import 'package:real_state_app/features/auth/login/cubit/login_cubit.dart';
import 'package:real_state_app/features/auth/sign_up/cubit/signup_cubit.dart';
import 'package:real_state_app/features/category/cubit/category_cubit.dart';
import 'package:real_state_app/features/chat/cubit/chat_cubit.dart';
import 'package:real_state_app/features/chat/data/models/chat_user_model.dart';
import 'package:real_state_app/features/chat/data/repositories/chat_repository.dart';
import 'package:real_state_app/features/chat/services/chat_service.dart';
import 'package:real_state_app/features/favourites/cubit/favorites_cubit.dart';
import 'package:real_state_app/features/home/cubit/project_cubit.dart';
import 'package:real_state_app/features/my_booking/cubit/booking_cubit.dart';
import 'package:real_state_app/features/my_previous%D9%80work/cubit/previous_works_cubit.dart';
import 'package:real_state_app/features/profile/cubit/profile_cubit.dart';
import 'package:real_state_app/features/search/cubit/search_cubit.dart';
import 'package:real_state_app/features/home/cubit/slider_cubit.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize dependencies
  await setupDependencies();

  // Theme service
  final themeService = getIt<ThemeService>();
  final isDarkMode = await themeService.isDarkMode();

  // Status bar color based on theme
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
    ),
  );

  // Check login
  final isLoggedIn = await SharedPreferencesHelper.isLoggedIn();
  final String initialRoute =
      isLoggedIn ? Routes.mainHomeScreen : Routes.splashScreen;

  runApp(MyApp(appRouter: AppRouter(), initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final ChatUser? chatUser;
  final AppRouter appRouter;
  final String initialRoute;

  const MyApp({
    super.key,
    this.chatUser,
    required this.appRouter,
    required this.initialRoute,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => getIt<LoginCubit>()),
            BlocProvider(create: (_) => getIt<SignupCubit>()),
            BlocProvider(create: (_) => getIt<ResetPasswordCubit>()),
            BlocProvider(create: (_) => getIt<VerifyOtpCubit>()),
            BlocProvider(create: (_) => getIt<PreviousWorksCubit>()),
            BlocProvider(create: (_) => getIt<CategoryCubit>()),
            BlocProvider(create: (_) => getIt<ProjectCubit>()),
            BlocProvider(create: (_) => getIt<SliderCubit>()),
            BlocProvider(create: (context) {
              try {
                debugPrint('[Main] Creating ChatCubit with dependencies...');
                final repo = getIt<ChatRepository>();
                if (repo == null) throw Exception('Failed to get ChatRepository');
                debugPrint('[Main] Got ChatRepository');
                
                final service = getIt<ChatService>();
                if (service == null) throw Exception('Failed to get ChatService');
                debugPrint('[Main] Got ChatService');
                
                return ChatCubit(service);
              } catch (e, stackTrace) {
                debugPrint('[Main] Error creating ChatCubit: $e');
                debugPrint('[Main] Stack trace: $stackTrace');
                rethrow;
              }
            }, lazy: false),
            BlocProvider(create: (_) => getIt<BookingCubit>(), lazy: false),
            BlocProvider(create: (_) => getIt<ProfileCubit>(), lazy: false),
            BlocProvider(create: (_) => getIt<FavoritesCubit>(), lazy: false),
            BlocProvider(create: (_) => getIt<MapSearchCubit>()),
            BlocProvider(create: (_) => getIt<ThemeCubit>(), lazy: false),
            BlocProvider(create: (_) => getIt<LocaleCubit>(), lazy: false),
          ],
          child: BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return BlocBuilder<LocaleCubit, LocaleState>(
                builder: (context, localeState) {
                  return MaterialApp(
                    debugShowCheckedModeBanner: false,
                    builder: (context, child) {
                      return MediaQuery(
                        data: MediaQuery.of(context)
                            .copyWith(textScaler: TextScaler.linear(1.0)),
                        child: child!,
                      );
                    },
                    theme: themeState.themeData,
                    locale: localeState.locale,
                    supportedLocales: const [
                      Locale('en', ''),
                      Locale('ar', ''),
                    ],
                    
                    initialRoute: initialRoute,
                    onGenerateRoute: appRouter.generateRoute,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
