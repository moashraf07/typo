import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theming/cubit/theme_cubit.dart';
import '../../../core/helpers/shared_preferences_helper.dart';
import '../../../core/widgets/network_image.dart';
import '../cubit/profile_cubit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ProfileCubit _profileCubit;
  late ThemeCubit _themeCubit;

  @override
  void initState() {
    super.initState();
    _profileCubit = context.read<ProfileCubit>();
    _themeCubit = context.read<ThemeCubit>();
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    await _profileCubit.loadUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),
                const Text(
                  "ملفي الشخصي",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                // User Info Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    border: Border.all(color: Colors.green),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      BlocBuilder<ProfileCubit, ProfileState>(
                        builder: (context, state) {
                          if (state.user?.image != null) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: SafeNetworkImage(
                                imageUrl: state.user!.image!,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            );
                          } else {
                            return CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.grey[300],
                              child: Icon(
                                Icons.person,
                                size: 35,
                                color: Theme.of(context).iconTheme.color,
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(width: 12),
                      BlocBuilder<ProfileCubit, ProfileState>(
                        builder: (context, state) {
                          if (state.isLoading) {
                            return const CircularProgressIndicator();
                          } else if (state.error != null) {
                            return Text(
                              state.error!,
                              style: const TextStyle(color: Colors.red),
                            );
                          } else if (state.user != null) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.user!.name ?? 'No name',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  state.user!.email ?? 'No email',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                if (state.user!.phone != null)
                                  Text(
                                    state.user!.phone!,
                                    style:
                                        const TextStyle(color: Colors.grey),
                                  ),
                              ],
                            );
                          } else {
                            return const Text("No user data available");
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Settings List
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      border: Border.all(color: Colors.green),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListView(
                      children: [
                        // buildMenuItem(Icons.favorite, "المفضلة", () {
                        //   Navigator.pushNamed(context, Routes.favoriteScreen);
                        // }),
                        buildMenuItem(Icons.calendar_today, "حجوزي", () {
                          Navigator.pushNamed(context, Routes.myBookingScreen);
                        }),
                        buildMenuItem(Icons.person, "تعديل الملف الشخصي", () {}),
                        buildMenuItem(Icons.language, "اللغة", () {}),
                        buildMenuItem(Icons.notifications, "الإشعارات", () {}),
                        buildSwitchItem(),
                        buildMenuItem(Icons.privacy_tip, "سياسة الخصوصية", () {}),
                        buildMenuItem(Icons.logout, "تسجيل الخروج", () async {
                          await SharedPreferencesHelper.clearUserSession();
                          if (mounted) {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              Routes.loginScreen,
                              (route) => false,
                            );
                          }
                        }, textColor: Colors.red),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildMenuItem(IconData icon, String title, Function()? onTap,
      {Color? textColor}) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? Colors.teal),
      title: Text(
        title,
        style: TextStyle(color: textColor ?? Colors.black),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 18),
      onTap: onTap,
    );
  }

  Widget buildSwitchItem() {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return SwitchListTile(
          secondary: const Icon(Icons.brightness_6, color: Colors.teal),
          title: const Text("الوضع المظلم"),
          value: state.isDark,
          onChanged: (val) {
            _themeCubit.toggleTheme();
          },
        );
      },
    );
  }
}
