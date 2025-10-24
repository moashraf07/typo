// File: lib/features/auth/forgot_password/ui/widgets/reset_password_form.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_state.dart';

import '../../../../../core/widgets/app_text_form_field.dart';
import '../../../../../core/widgets/password_visibility_icon.dart';


class ResetPasswordForm extends StatefulWidget {
  final String phone;
  final Function() onPasswordReset;

  const ResetPasswordForm({
    super.key,
    required this.phone,
    required this.onPasswordReset,
  });

  @override
  State<ResetPasswordForm> createState() => _ResetPasswordFormState();
}

class _ResetPasswordFormState extends State<ResetPasswordForm> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextFormField(
            controller: _passwordController,
            hintText: 'كلمة المرور الجديدة',
            labelText: 'كلمة المرور الجديدة *',
            isObscureText: !_isPasswordVisible,
            suffixIcon: PasswordVisibilityIcon(
              isVisible: _isPasswordVisible,
              onTap: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password is required';
              }
              if (value.length < 8) {
                return 'Password must be at least 8 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          AppTextFormField(
            controller: _confirmPasswordController,
            hintText: 'تأكيد كلمة المرور',
            labelText: 'تأكيد كلمة المرور *',
            isObscureText: !_isConfirmPasswordVisible,
            suffixIcon: PasswordVisibilityIcon(
              isVisible: _isConfirmPasswordVisible,
              onTap: () {
                setState(() {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                });
              },
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
            listener: (context, state) {
              if (state is PasswordResetSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                  ),
                );
                widget.onPasswordReset();
              } else if (state is ResetPasswordError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              return ElevatedButton(
                onPressed: state is ResettingPassword 
                  ? null 
                  : _handleResetPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: state is ResettingPassword
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'تغيير كلمة المرور',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _handleResetPassword() {
    if (_formKey.currentState!.validate()) {
      context.read<ResetPasswordCubit>().resetPassword(
        widget.phone,
        _passwordController.text,
        _confirmPasswordController.text,
      );
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
