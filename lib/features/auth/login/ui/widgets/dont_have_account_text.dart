import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:real_state_app/core/helpers/extensions.dart';



import '../../../../../core/routing/routes.dart';
import '../../../../../core/theming/styles.dart';

class DontHaveAccountText extends StatelessWidget {
  const DontHaveAccountText({super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: [
          TextSpan(
            text: 'ليس لديك حساب بعد؟',
            style: TextStyles.font13DarkBlueRegular,
          ),
          TextSpan(
            text: '  تسجيل الدخول',
            style: TextStyles.font13BlueSemiBold,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                context.pushReplacementNamed(Routes.signUpScreen);
              },
          ),
        ],
      ),
    );
  }
}
