import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:real_state_app/core/di/dependency_injection.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';
import 'package:real_state_app/core/routing/routes.dart';
import 'package:real_state_app/features/favorites/view/favorites_screen.dart';
import 'package:real_state_app/features/my_booking/cubit/booking_cubit.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:real_state_app/features/home/cubit/project_cubit.dart';
import 'package:real_state_app/features/auth/forgot_password/data/repos/reset_pass_repo.dart';
import 'package:real_state_app/features/auth/forgot_password/ui/screens/forgot_password_screen.dart';
import 'package:real_state_app/features/auth/login/ui/login_screen.dart';
import 'package:real_state_app/features/auth/sign_up/cubit/signup_cubit.dart';
import 'package:real_state_app/features/auth/sign_up/data/repos/signup_repository.dart';
import 'package:real_state_app/features/auth/sign_up/ui/signup_screen.dart';
import 'package:real_state_app/features/auth/verity_otp/view/verity_otp_screen.dart';
import 'package:real_state_app/features/category/view/category_screen.dart';
import 'package:real_state_app/features/chat/view/chat_details_screen.dart';
import 'package:real_state_app/features/chat/view/chat_screen.dart';
import 'package:real_state_app/features/home/data/models/project_details_model.dart';
import 'package:real_state_app/features/home/view/home_screen.dart';
import 'package:real_state_app/features/home/view/main_home_screen.dart';
import 'package:real_state_app/features/home/view/property_details_screen.dart';
import 'package:real_state_app/features/my_booking/view/my_booking_screen.dart';
import 'package:real_state_app/features/my_previous%D9%80work/cubit/previous_works_cubit.dart';
import 'package:real_state_app/features/my_previous%D9%80work/data/repos/previous_works_repository.dart';
import 'package:real_state_app/features/my_previous%D9%80work/view/previous_works_screen.dart';
import 'package:real_state_app/features/my_projects/view/my_project_details_screen.dart';
import 'package:real_state_app/features/my_projects/view/my_projects.dart';
import 'package:real_state_app/features/onboarding/onboarding_screen.dart';
import 'package:real_state_app/features/onboarding/splash_screen.dart';
import 'package:real_state_app/features/profile/view/profile_screen.dart';
import 'package:real_state_app/features/projects_near_your_location/view/projects_near_your_location_screen.dart';
import 'package:real_state_app/features/search/view/map_search_screen.dart';

class AppRouter {
  Route generateRoute(RouteSettings settings) {
    final arguments = settings.arguments;

    switch (settings.name) {
      case Routes.splashScreen:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case Routes.onBoardingScreen:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());

      case Routes.loginScreen:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case Routes.signUpScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => SignupCubit(
              SignupRepository(client: http.Client()),
            ),
            child: const SignupScreen(),
          ),
        );

      case Routes.forgotPasswordScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) {
              // Use the Dio instance from dependency injection
              final dio = getIt<Dio>();
              return ResetPasswordCubit(
                ResetPasswordRepository(dio: dio),
              );
            },
            child: const ForgotPasswordScreen(),
          ),
        );

      case Routes.verifyOtpScreen:
        final phone = arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => VerifyOtpScreen(phone: phone),
        );

      // case Routes.homeScreen:
      //   return MaterialPageRoute(builder: (_) => const HomeScreen());

      case Routes.mainHomeScreen:
        return MaterialPageRoute(builder: (_) => const MainHomeScreen());

      case Routes.chatScreen:
        return MaterialPageRoute(builder: (_) => const ChatScreen());

      case Routes.chatDetailsScreen:
        final String? initialMessage = arguments as String?;
        return MaterialPageRoute(builder: (_) => ChatDetailsScreen(initialMessage: initialMessage));

      case Routes.categoryScreen:
        return MaterialPageRoute(builder: (_) => const CategoryScreen());

      case Routes.profileScreen:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case Routes.myProjectsScreen:
        return MaterialPageRoute(builder: (_) => const MyProjectsScreen());

      case Routes.myProjectDetailsScreen:
        return MaterialPageRoute(builder: (_) => const MyProjectDetailsScreen());

      case Routes.myBookingScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => getIt<BookingCubit>(),
            child: const MyBookingScreen(),
          ),
        );

      case Routes.propertyDetailsScreen:
        final Map<String, dynamic> projectData =
            settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => PropertyDetailsScreen(
            project: ProjectDetails.fromJson(projectData),
          ),
        );

      // case Routes.mapSearchScreen:
      //   return MaterialPageRoute(builder: (_) => const MapSearchScreen());

      case Routes.previousWorksScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) {
              // Use the Dio instance from dependency injection
              final dio = getIt<Dio>();
              return PreviousWorksCubit(
                PreviousWorksRepository(dio: dio),
              );
            },
            child: const PreviousWorksPage(),
          ),
        );

      case Routes.nearbyProjectsScreen:
        final args = arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (context) => BlocProvider<ProjectCubit>(
            create: (context) => getIt<ProjectCubit>(),
            child: ProjectsNearYourLocationScreen(
              latitude: args?['latitude'],
              longitude: args?['longitude'],
              locationName: args?['locationName'] ?? '',
            ),
          ),
        );

      case Routes.favoritesScreen:
        return MaterialPageRoute(
          builder: (_) => const FavoritesScreen(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Builder(
                builder: (context) => Text(context.tr('route_not_found')),
              ),
            ),
          ),
        );
    }
  }
}