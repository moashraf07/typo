import 'package:flutter/material.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';
import '../../../../core/theming/assets_images.dart';
import '../main_home_screen.dart';

class BottomNavigation extends StatelessWidget {
  const BottomNavigation({
    super.key,
    required this.onTap,
    required this.selectedIndex,
  });

  final void Function(int) onTap;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: BottomNavigationBar(
        selectedFontSize: 16,
        unselectedFontSize: 13,
        backgroundColor: Colors.transparent,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black54,
        currentIndex: selectedIndex,
        onTap: onTap,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              AssetsImage.home,
              width: 50,
              height: 50,
            ),
            label: context.tr('home'),
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              AssetsImage.msg,
              width: 50,
              height: 50,
            ),
            label: context.tr('messages'),
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              AssetsImage.icon_work_experience,
              width: 50,
              height: 50,
            ),
            label: context.tr('previous_work'),
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              AssetsImage.idea,
              width: 50,
              height: 50,
            ),
            label: context.tr('my_projects'),
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              AssetsImage.favorite,
              width: 50,
              height: 50,
            ),
            label: context.tr('favorites'),
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              AssetsImage.profileIcon,
              width: 50,
              height: 50,
            ),
            label: context.tr('my_profile'),
          ),
        ],
      ),
    );
  }
}
