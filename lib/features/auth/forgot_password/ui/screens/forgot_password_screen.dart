// File: lib/features/auth/forgot_password/ui/forgot_password_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/helpers/dio_client.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:real_state_app/features/auth/forgot_password/data/repos/reset_pass_repo.dart';
import 'package:real_state_app/features/auth/forgot_password/ui/widgets/enter_phone_form.dart';
import 'package:real_state_app/features/auth/forgot_password/ui/widgets/reset_password_form.dart';
import 'package:real_state_app/features/auth/forgot_password/ui/widgets/verify_otp_form.dart';



class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  String? _phone;
  bool _otpVerified = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ResetPasswordCubit(
        ResetPasswordRepository(dio: DioClient.createDio()),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('نسيت كلمة المرور'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                if (_phone == null) ...[
                  const Text(
                    'أدخل رقم هاتفك',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'سنرسل لك رمز تحقق لإعادة تعيين كلمة المرور',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 32),
                  EnterPhoneForm(
                    onOtpSent: (phone) {
                      setState(() {
                        _phone = phone;
                      });
                    },
                  ),
                ] else if (!_otpVerified) ...[
                  const Text(
                    'التحقق من الرمز',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  VerifyOtpForm(
                    phone: _phone!,
                    onOtpVerified: () {
                      setState(() {
                        _otpVerified = true;
                      });
                    },
                  ),
                ] else ...[
                  const Text(
                    'تعيين كلمة مرور جديدة',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ResetPasswordForm(
                    phone: _phone!,
                    onPasswordReset: () {
                      Navigator.of(context).pop(); // Return to login screen
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
