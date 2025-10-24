import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

import '../../../../core/routing/routes.dart';
import '../../../../core/theming/styles.dart';
import '../../login/ui/widgets/terms_and_conditions_text.dart';
import '../data/repos/signup_repository.dart';
import '../cubit/signup_cubit.dart';
import 'widgets/already_have_account_text.dart';
import 'widgets/sign_up_form.dart';

// دالة بسيطة للمسافات الرأسية
Widget verticalSpace(double height) => SizedBox(height: height);

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignupCubit(
        SignupRepository(client: http.Client()),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 30.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إنشاء حساب',
                  style: TextStyles.font24BlueBold,
                ),
                verticalSpace(8),
                Text(
                  'سجّل الآن وابدأ باستكشاف كل ما يقدمه تطبيقنا.\nيسعدنا انضمامك إلى مجتمعنا!',
                  style: TextStyles.font14GrayRegular,
                ),
                verticalSpace(36),
                BlocConsumer<SignupCubit, SignupState>(
                  listener: (context, state) {
                    if (state is SignupError) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.white),
                              const SizedBox(width: 8),
                              Expanded(child: Text(state.message)),
                            ],
                          ),
                          backgroundColor: Colors.red,
                          duration: const Duration(seconds: 4),
                        ),
                      );
                    } else if (state is SignupSuccess) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم إنشاء الحساب بنجاح'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );

                      Future.delayed(
                        const Duration(seconds: 1),
                        () {
                          if (context.mounted) {
                            Navigator.pushReplacementNamed(
                              context,
                              Routes.verifyOtpScreen,
                              arguments: state.data['phone'] as String,
                            );
                          }
                        },
                      );
                    }
                  },
                  builder: (context, state) {
                    return Column(
                      children: [
                        const SignupForm(),
                        verticalSpace(16),
                        const TermsAndConditionsText(),
                        verticalSpace(30),
                        const AlreadyHaveAccountText(),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
