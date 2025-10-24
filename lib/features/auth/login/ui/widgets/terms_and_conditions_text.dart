import 'package:flutter/material.dart';

import '../../../../../core/theming/styles.dart';

class TermsAndConditionsText extends StatelessWidget {
  const TermsAndConditionsText({super.key});

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: [
          TextSpan(
            text: 'بتسجيل الدخول، فإنك توافق على',
            style: TextStyles.font13GrayRegular,
          ),
          TextSpan(
            text: '  الشروط والأحكام  ',
            style: TextStyles.font13DarkBlueMedium,
          ),
          TextSpan(
            text: ' و',
            style: TextStyles.font13GrayRegular.copyWith(height: 1.5),
          ),
          TextSpan(
            text: ' سياسة الخصوصية',
            style: TextStyles.font13DarkBlueMedium,
          ),
        ],
      ),
    );
  }
}
