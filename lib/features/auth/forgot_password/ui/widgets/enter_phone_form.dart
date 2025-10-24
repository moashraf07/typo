// File: lib/features/auth/forgot_password/ui/widgets/enter_phone_form.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_state.dart';
import '../../../../../core/widgets/app_text_form_field.dart';


class EnterPhoneForm extends StatefulWidget {
  final Function(String) onOtpSent;
  
  const EnterPhoneForm({
    super.key,
    required this.onOtpSent,
  });

  @override
  State<EnterPhoneForm> createState() => _EnterPhoneFormState();
}

class _EnterPhoneFormState extends State<EnterPhoneForm> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextFormField(
            controller: _phoneController,
            hintText: 'رقم الهاتف',
            labelText: 'رقم الهاتف *',
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Phone number is required';
              }
              String cleanPhone = value.trim().replaceAll(RegExp(r'[^0-9]'), '');
              if (cleanPhone.length < 10 || cleanPhone.length > 15) {
                return 'Phone number must be between 10 and 15 digits';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
            listener: (context, state) {
              if (state is OtpSent) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                  ),
                );
                widget.onOtpSent(_phoneController.text.trim());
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
                onPressed: state is SendingOtp 
                  ? null 
                  : _handleSendOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: state is SendingOtp
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'إرسال رمز التحقق',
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

  void _handleSendOtp() {
    if (_formKey.currentState!.validate()) {
      context.read<ResetPasswordCubit>().sendOtp(
        _phoneController.text.trim(),
      );
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }
}
