// File: lib/features/auth/presentation/cubit/reset_password_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/auth/forgot_password/cubit/forgot_password_state.dart';
import 'package:real_state_app/features/auth/forgot_password/data/repos/reset_pass_repo.dart';



class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  final ResetPasswordRepository _repository;

  ResetPasswordCubit(this._repository) : super(ResetPasswordInitial());

  /// Step 1: Send OTP to phone number
  Future<void> sendOtp(String phone) async {
    emit(SendingOtp());

    final result = await _repository.sendOtp(phone);
    
    result.fold(
      (failure) => emit(ResetPasswordError(failure.message)),
      (data) {
        String message;
        if (data['message'] is String) {
          message = data['message'] as String;
        } else {
          message = 'OTP sent successfully';
        }
        emit(OtpSent(message));
      },
    );
  }

  /// Step 2: Confirm OTP
  Future<void> confirmOtp(String phone, String otp) async {
    emit(ConfirmingOtp());

    final result = await _repository.confirmOtp(phone, otp);
    
    result.fold(
      (failure) => emit(ResetPasswordError(failure.message)),
      (data) {
        String message = 'OTP verified successfully';
        if (data['message'] is String) {
          message = data['message'] as String;
        }
        emit(OtpConfirmed(message));
      },
    );
  }

  /// Step 3: Reset password with new password
  Future<void> resetPassword(
    String phone,
    String password,
    String confirmPassword,
  ) async {
    emit(ResettingPassword());

    final result = await _repository.resetPassword(
      phone,
      password,
      confirmPassword,
    );
    
    result.fold(
      (failure) => emit(ResetPasswordError(failure.message)),
      (data) {
        String message = 'Password reset successfully';
        if (data['message'] is String) {
          message = data['message'] as String;
        }
        emit(PasswordResetSuccess(message));
      },
    );
  }

  /// Reset to initial state (useful for navigation back)
  void resetState() {
    emit(ResetPasswordInitial());
  }
}
