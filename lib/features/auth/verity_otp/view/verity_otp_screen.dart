import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:http/http.dart' as http;
import '../data/cubit/verify_otp_cubit.dart';
import '../data/repositories/verify_otp_repository.dart';
import '../../../../core/routing/routes.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String phone;

  const VerifyOtpScreen({
    super.key,
    required this.phone,
  });

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  // Define the main color directly
  static const Color primaryColor = Color(0xFF2196F3);

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  void _verifyOtp() {
    if (_formKey.currentState!.validate()) {
      if (otpController.text.length != 4) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الرجاء إدخال رمز مكون من 4 أرقام')),
        );
        return;
      }

      context.read<VerifyOtpCubit>().verifyOtp(
            phone: widget.phone,
            otp: otpController.text,
          );
    }
  }

  void _resendOtp() {
    context.read<VerifyOtpCubit>().resendOtp(
          phone: widget.phone,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VerifyOtpCubit(
        repository: VerifyOtpRepository(client: http.Client()),
      ),
      child: BlocConsumer<VerifyOtpCubit, VerifyOtpState>(
        listener: (context, state) {
          if (state is VerifyOtpSuccess) {
            Navigator.pushReplacementNamed(context, Routes.homeScreen);
          } else if (state is VerifyOtpError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is ResendOtpSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        "التحقق من OTP",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Quicksand',
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "أدخل رمز التحقق المرسل إلى رقم الهاتف ${widget.phone}",
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Poppins',
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 60),
                      PinCodeTextField(
                        controller: otpController,
                        appContext: context,
                        length: 4,
                        keyboardType: TextInputType.number,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(8),
                          fieldHeight: 50,
                          fieldWidth: 45,
                          activeFillColor: Colors.white,
                          activeColor: primaryColor,
                          inactiveColor: Colors.grey,
                          selectedColor: primaryColor,
                        ),
                        animationDuration: const Duration(milliseconds: 300),
                        enableActiveFill: false,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء إدخال الرمز';
                          }
                          if (value.length != 4) {
                            return 'الرجاء إدخال رمز مكون من 4 أرقام';
                          }
                          if (int.tryParse(value) == null) {
                            return 'الرمز يجب أن يحتوي على أرقام فقط';
                          }
                          return null;
                        },
                        onCompleted: (value) => _verifyOtp(),
                        onChanged: (value) {},
                      ),
                      const SizedBox(height: 60),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: state is VerifyOtpLoading ? null : _verifyOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            disabledBackgroundColor: primaryColor.withOpacity(0.6),
                          ),
                          child: state is VerifyOtpLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                              : const Text(
                                  "تحقق",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Poppins',
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: TextButton(
                          onPressed:
                              state is VerifyOtpLoading ? null : _resendOtp,
                          child: Text(
                            "إعادة إرسال الرمز",
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Poppins',
                              color: state is VerifyOtpLoading
                                  ? Colors.grey
                                  : primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
