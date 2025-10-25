import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/di/dependency_injection.dart';
import 'package:real_state_app/core/localization/cubit/locale_cubit.dart';
import 'package:real_state_app/features/chat/cubit/chat_cubit.dart';
import 'package:real_state_app/features/chat/view/chat_screen.dart';
import 'package:real_state_app/features/favourites/view/favorite_screen.dart';
import 'package:real_state_app/features/home/view/home_screen.dart';
import 'package:real_state_app/features/home/view/widgets/bottom_navigation.dart';
import 'package:real_state_app/features/my_previous%D9%80work/view/previous_works_screen.dart';
import 'package:real_state_app/features/my_projects/cubit/projects_cubit.dart';
import 'package:real_state_app/features/my_projects/view/my_projects.dart';
import 'package:real_state_app/features/profile/view/profile_screen.dart';


class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int selectedIndex = 0;
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();

  final List<Widget> screens = [
    const HomeScreen(),
    const ChatScreen(),
    const PreviousWorksPage(),
    BlocProvider(
      create: (context) => getIt<ProjectsCubit>(),
      child: const MyProjectsScreen(),
    ),
    const FavoriteScreen(),
    const ProfileScreen(),
  ];

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        key: scaffoldKey,
        bottomNavigationBar: BottomNavigation(
          onTap: onItemTapped,
          selectedIndex: selectedIndex,
        ),
        body: screens.elementAt(selectedIndex),
      );
    
  }
}
