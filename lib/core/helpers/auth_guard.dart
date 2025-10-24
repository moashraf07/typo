import 'package:flutter/material.dart';
import '../helpers/shared_preferences_helper.dart';
import '../routing/routes.dart';

class AuthGuard {
  static Future<bool> isAuthenticated(BuildContext context) async {
    final isLoggedIn = await SharedPreferencesHelper.isLoggedIn();
    final token = await SharedPreferencesHelper.getToken();
    
    if (!isLoggedIn || token == null || token.isEmpty) {
      // Navigate to login screen
      Navigator.of(context).pushReplacementNamed(Routes.loginScreen);
      return false;
    }
    
    return true;
  }

  static Future<void> logout(BuildContext context) async {
    await SharedPreferencesHelper.clearUserSession();
    Navigator.of(context).pushReplacementNamed(Routes.loginScreen);
  }
}
