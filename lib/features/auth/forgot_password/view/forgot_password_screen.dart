
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/routing/routes.dart';
import '../../../../../core/theming/colors.dart';
import '../../../../../core/theming/styles.dart';
import '../../../../../core/widgets/app_text_button.dart';
import '../../../../../core/widgets/app_text_form_field.dart';
import '../cubit/forgot_password_cubit.dart';
import '../cubit/forgot_password_state.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _phoneFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  String? _phone;
  bool _otpVerified = false;

  String _formatPhoneNumber(String phone) {
    // Remove any non-digit characters
    String cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    // If it's already a complete number with country code, return it
    if (cleanPhone.length > 9 && cleanPhone.startsWith('966')) {
      return cleanPhone;
    }
    
    // If it starts with '05', remove the '0'
    if (cleanPhone.startsWith('05')) {
      cleanPhone = cleanPhone.substring(1);
    }
    
    // Add country code if not present
    if (cleanPhone.length == 9 && cleanPhone.startsWith('5')) {
      return '966$cleanPhone';
    }
    
    return cleanPhone;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
      listener: (context, state) {
        if (state is OtpSent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.green),
          );
          setState(() {
            _phone = _phoneController.text.trim();
          });
        } else if (state is OtpConfirmed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.green),
          );
          setState(() {
            _otpVerified = true;
          });
        } else if (state is PasswordResetSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.green),
          );
          Navigator.pop(context); // Return to login screen
        } else if (state is ResetPasswordError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
      backgroundColor: Colors.white,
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
                Form(
                  key: _phoneFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextFormField(
                        labelText: 'رقم الهاتف',
                        hintText: '5XXXXXXXX',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'رقم الهاتف مطلوب';
                          }
                          final cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');
                          
                          if (!cleanPhone.startsWith('5')) {
                            return 'يجب أن يبدأ الرقم بـ 5';
                          }
                          
                          if (cleanPhone.length != 9) {
                            return 'يجب أن يتكون الرقم من 9 أرقام';
                          }
                          return null;
                        },
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(9),
                        ],
                      ),
                      const SizedBox(height: 24),
                      AppTextButton(
                        buttonText: state is SendingOtp ? "" : "إرسال رمز التحقق",
                        textStyle: TextStyles.font16WhiteSemiBold,
                        onPressed: state is SendingOtp ? () {} : () {
                          if (_phoneFormKey.currentState!.validate()) {
                            final formattedPhone = _formatPhoneNumber(_phoneController.text.trim());
                            context.read<ResetPasswordCubit>().sendOtp(formattedPhone);
                          }
                        },
                      ),
                    ],
                  ),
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
                Form(
                  key: _otpFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextFormField(
                        labelText: 'رمز التحقق',
                        hintText: 'أدخل رمز التحقق',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء إدخال رمز التحقق';
                          }
                          if (value.length < 4) {
                            return 'رمز التحقق يجب أن يكون 4 أرقام على الأقل';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      AppTextButton(
                        buttonText: state is ConfirmingOtp ? "" : "تأكيد الرمز",
                        textStyle: TextStyles.font16WhiteSemiBold,
                        onPressed: state is ConfirmingOtp ? (){} : () {
                          if (_otpFormKey.currentState!.validate()) {
                            context.read<ResetPasswordCubit>().confirmOtp(
                              _phone!,
                              _otpController.text.trim(),
                            );
                          }
                        },
                      ),
                    ],
                  ),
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
                Form(
                  key: _passwordFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextFormField(
                        labelText: 'كلمة المرور الجديدة',
                        hintText: 'أدخل كلمة المرور الجديدة',
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء إدخال كلمة المرور';
                          }
                          if (value.length < 8) {
                            return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextFormField(
                        labelText: 'تأكيد كلمة المرور',
                        hintText: 'أعد إدخال كلمة المرور',
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء تأكيد كلمة المرور';
                          }
                          if (value != _passwordController.text) {
                            return 'كلمة المرور غير متطابقة';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      AppTextButton(
                        buttonText: state is ResettingPassword ? "" : "تغيير كلمة المرور",
                        textStyle: TextStyles.font16WhiteSemiBold,
                        onPressed: state is ResettingPassword ? () {} : () {
                          if (_passwordFormKey.currentState!.validate()) {
                            context.read<ResetPasswordCubit>().resetPassword(
                              _phone!,
                              _passwordController.text.trim(),
                              _confirmPasswordController.text.trim(),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  },
);
}
}
