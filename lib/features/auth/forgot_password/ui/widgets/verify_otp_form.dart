// File: lib/features/auth/forgot_password/ui/widgets/verify_otp_form.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_state.dart';

import '../../../../../core/widgets/app_text_form_field.dart';


class VerifyOtpForm extends StatefulWidget {
  final String phone;
  final Function() onOtpVerified;

  const VerifyOtpForm({
    super.key,
    required this.phone,
    required this.onOtpVerified,
  });

  @override
  State<VerifyOtpForm> createState() => _VerifyOtpFormState();
}

class _VerifyOtpFormState extends State<VerifyOtpForm> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'تم إرسال رمز التحقق إلى ${widget.phone}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),
          AppTextFormField(
            controller: _otpController,
            hintText: 'رمز التحقق',
            labelText: 'رمز التحقق *',
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'OTP is required';
              }
              if (value.trim().length < 4) {
                return 'OTP must be at least 4 digits';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
            listener: (context, state) {
              if (state is OtpConfirmed) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                  ),
                );
                widget.onOtpVerified();
              } else if (state is ResetPasswordError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              } else if (state is OtpSent) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton(
                    onPressed: state is ConfirmingOtp 
                      ? null 
                      : _handleVerifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: state is ConfirmingOtp
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'التحقق من الرمز',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: state is SendingOtp ? null : _handleResendOtp,
                    child: state is SendingOtp
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('إعادة إرسال الرمز'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _handleVerifyOtp() {
    if (_formKey.currentState!.validate()) {
      context.read<ResetPasswordCubit>().confirmOtp(
        widget.phone,
        _otpController.text.trim(),
      );
    }
  }

  void _handleResendOtp() {
    context.read<ResetPasswordCubit>().sendOtp(widget.phone);
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }
}
