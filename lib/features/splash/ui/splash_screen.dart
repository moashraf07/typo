import 'package:flutter/material.dart';
import '../../../core/helpers/shared_preferences_helper.dart';
import '../../../core/routing/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Add a minimum delay to show splash screen
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;

    // Check authentication status
    final isLoggedIn = await SharedPreferencesHelper.isLoggedIn();
    if (!mounted) return;

    // Navigate based on auth status
    if (isLoggedIn) {
      Navigator.pushReplacementNamed(context, Routes.mainHomeScreen);
    } else {
      Navigator.pushReplacementNamed(context, Routes.loginScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Add your splash screen logo or animation here
            Image.asset(
              'assets/images/logo.png',
              width: 200,
              height: 200,
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
