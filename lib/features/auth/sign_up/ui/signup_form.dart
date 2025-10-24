// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../../../../core/helpers/app_regex.dart';
// import '../../../../../core/widgets/app_text_form_field.dart';
// import '../../cubit/signup_cubit.dart';

// class SignupForm extends StatefulWidget {
//   final void Function(String email) onSignupSuccess;
  
//   const SignupForm({
//     super.key,
//     required this.onSignupSuccess,
//   });

//   @override
//   SignupFormState createState() => SignupFormState();
// }

// class SignupFormState extends State<SignupForm> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//   bool _isObscureText = true;

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _phoneController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<SignupCubit, SignupState>(
//       listener: (context, state) {
//         print('\n=== Signup State Change ===');
//         print('Current State: ${state.runtimeType}');
//         print('Timestamp: ${DateTime.now()}');
        
//         if (state is SignupLoading) {
//           print('🔄 API Call Status: Loading');
//           print('Request Details:');
//           print('- Name: ${_nameController.text.trim()}');
//           print('- Email: ${_emailController.text.trim()}');
//           print('- Phone: ${_phoneController.text.trim()}');
//           print('- Password Length: ${_passwordController.text.length}');
          
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Processing signup...'),
//               duration: Duration(seconds: 1),
//             ),
//           );
//         } else if (state is SignupSuccess) {
//           print('✅ API Call Status: Success');
//           print('Response received successfully');
//           print('Proceeding with OTP verification for email: ${_emailController.text.trim()}');
          
//           ScaffoldMessenger.of(context).clearSnackBars();
          
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Signup successful! Proceeding to verification...'),
//               backgroundColor: Colors.green,
//             ),
//           );

//           Future.delayed(const Duration(milliseconds: 500), () {
//             if (mounted) {
//               print('Navigating to OTP screen...');
//               widget.onSignupSuccess(_emailController.text.trim());
//             }
//           });
//         } else if (state is SignupError) {
//           print('❌ API Call Status: Error');
//           print('Error Details:');
//           print('- Message: ${state.message}');
          
//           // Clear any existing snackbars
//           ScaffoldMessenger.of(context).clearSnackBars();
          
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(state.message),
//               backgroundColor: Colors.red,
//               duration: const Duration(seconds: 3),
//               action: SnackBarAction(
//                 label: 'OK',
//                 textColor: Colors.white,
//                 onPressed: () {
//                   ScaffoldMessenger.of(context).hideCurrentSnackBar();
//                 },
//               ),
//             ),
//           );
//         }
//       },
//       child: Form(
//       key: _formKey,
//       child: Column(
//         children: [
//           AppTextFormField(
//             controller: _nameController,
//             hintText: 'الاسم',
//             labelText: 'الاسم',
//             validator: (value) {
//               if (value == null || value.trim().isEmpty) {
//                 return 'Please enter your name';
//               }
//               if (value.trim().length < 2) {
//                 return 'Name must be at least 2 characters';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 16),
//           AppTextFormField(
//             controller: _emailController,
//             hintText: 'البريد الإلكتروني',
//             labelText: 'البريد الإلكتروني',
//             validator: (value) {
//               if (value == null || value.trim().isEmpty) {
//                 return 'Please enter your email';
//               }
//               if (!AppRegex.isEmailValid(value.trim())) {
//                 return 'Please enter a valid email address';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 16),
//           AppTextFormField(
//             controller: _phoneController,
//             hintText: 'رقم الهاتف *',
//             labelText: 'رقم الهاتف *',
//             validator: (value) {
//               if (value == null || value.trim().isEmpty) {
//                 return 'Phone number is required';
//               }
//               // Remove any spaces or special characters
//               String cleanPhone = value.trim().replaceAll(RegExp(r'[^0-9]'), '');
              
//               if (cleanPhone.length < 10 || cleanPhone.length > 15) {
//                 return 'Phone number must be between 10 and 15 digits';
//               }
//               if (!cleanPhone.startsWith('0') && !cleanPhone.startsWith('5')) {
//                 return 'Phone number must start with 0 or 5';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 16),
//           AppTextFormField(
//             controller: _passwordController,
//             hintText: 'كلمة المرور',
//             labelText: 'كلمة المرور',
//             isObscureText: _isObscureText,
//             suffixIcon: IconButton(
//               onPressed: () {
//                 setState(() {
//                   _isObscureText = !_isObscureText;
//                 });
//               },
//               icon: Icon(
//                 _isObscureText ? Icons.visibility_off : Icons.visibility,
//               ),
//             ),
//             validator: (value) {
//               if (value == null || value.isEmpty) {
//                 return 'Please enter a password';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 16),
//           AppTextFormField(
//             controller: _confirmPasswordController,
//             hintText: 'تأكيد كلمة المرور',
//             labelText: 'تأكيد كلمة المرور',
//             isObscureText: _isObscureText,
//             suffixIcon: IconButton(
//               onPressed: () {
//                 setState(() {
//                   _isObscureText = !_isObscureText;
//                 });
//               },
//               icon: Icon(
//                 _isObscureText ? Icons.visibility_off : Icons.visibility,
//               ),
//             ),
//             validator: (value) {
//               if (value == null || value.isEmpty) {
//                 return 'Please confirm your password';
//               }
//               if (value != _passwordController.text) {
//                 return 'Passwords do not match';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 24),
//           SizedBox(
//             width: double.infinity,
//             height: 52,
//             child: BlocBuilder<SignupCubit, SignupState>(
//               builder: (context, state) {
//                 return ElevatedButton(
//                   onPressed: state is SignupLoading ? null : _handleSignup,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   child: state is SignupLoading
//                       ? const CircularProgressIndicator(color: Colors.white)
//                       : const Text(
//                           'إنشاء حساب',
//                           style: TextStyle(
//                             fontSize: 16,
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     ),
//     );
//   }

//   bool _validateFields() {
//     final errors = <String>[];
    
//     // Name validation
//     if (_nameController.text.trim().isEmpty) {
//       errors.add('Please enter your name');
//     } else if (_nameController.text.trim().length < 2) {
//       errors.add('Name must be at least 2 characters');
//     }

//     // Email validation
//     if (_emailController.text.trim().isEmpty) {
//       errors.add('Please enter your email');
//     } else if (!AppRegex.isEmailValid(_emailController.text.trim())) {
//       errors.add('Please enter a valid email address');
//     }

//     // Phone validation
//     String cleanPhone = _phoneController.text.trim().replaceAll(RegExp(r'[^0-9]'), '');
//     if (_phoneController.text.trim().isEmpty) {
//       errors.add('Phone number is required');
//     } else if (cleanPhone.length < 10 || cleanPhone.length > 15) {
//       errors.add('Phone number must be between 10 and 15 digits');
//     } else if (!cleanPhone.startsWith('0') && !cleanPhone.startsWith('5')) {
//       errors.add('Phone number must start with 0 or 5');
//     }

//     // Password validation
//     if (_passwordController.text.isEmpty) {
//       errors.add('Please enter a password');
//     } else if (_passwordController.text.length < 6) {
//       errors.add('Password must be at least 6 characters');
//     }

//     // Confirm password validation
//     if (_confirmPasswordController.text.isEmpty) {
//       errors.add('Please confirm your password');
//     } else if (_passwordController.text != _confirmPasswordController.text) {
//       errors.add('Passwords do not match');
//     }

//     // Show errors if any
//     if (errors.isNotEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: errors.map((error) => Text('• $error')).toList(),
//           ),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 4),
//           action: SnackBarAction(
//             label: 'OK',
//             textColor: Colors.white,
//             onPressed: () {
//               ScaffoldMessenger.of(context).hideCurrentSnackBar();
//             },
//           ),
//         ),
//       );
//       return false;
//     }

//     return true;
//   }

//   void _handleSignup() {
//     // Hide any existing snackbars
//     ScaffoldMessenger.of(context).hideCurrentSnackBar();
    
//     // First check if the form validators pass
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     // Then perform our additional validation
//     if (!_validateFields()) {
//       return;
//     }

//     // Clean up the input data
//     final name = _nameController.text.trim();
//     final email = _emailController.text.trim();
//     final phone = _phoneController.text.trim().replaceAll(RegExp(r'[^0-9]'), '');
//     final password = _passwordController.text;
    
//     try {
//       context.read<SignupCubit>().signup(
//         name: name,
//         email: email,
//         phone: phone,
//         password: password,
//         passwordConfirmation: password,
//       );
//     } catch (e, stackTrace) {
//       debugPrint('Error during signup: $e');
//       debugPrint('Stack trace: $stackTrace');
      
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text('An unexpected error occurred. Please try again.'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//           action: SnackBarAction(
//             label: 'Dismiss',
//             textColor: Colors.white,
//             onPressed: () {
//               ScaffoldMessenger.of(context).hideCurrentSnackBar();
//             },
//           ),
//         ),
//       );
//     }
//   }
// }
