// File: lib/features/auth/presentation/cubit/reset_password_state.dart

import 'package:equatable/equatable.dart';

abstract class ResetPasswordState extends Equatable {
  const ResetPasswordState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ResetPasswordInitial extends ResetPasswordState {}

/// Step 1: Send OTP States
class SendingOtp extends ResetPasswordState {}

class OtpSent extends ResetPasswordState {
  final String message;

  const OtpSent(this.message);

  @override
  List<Object?> get props => [message];
}

/// Step 2: Confirm OTP States
class ConfirmingOtp extends ResetPasswordState {}

class OtpConfirmed extends ResetPasswordState {
  final String message;

  const OtpConfirmed(this.message);

  @override
  List<Object?> get props => [message];
}

/// Step 3: Reset Password States
class ResettingPassword extends ResetPasswordState {}

class PasswordResetSuccess extends ResetPasswordState {
  final String message;

  const PasswordResetSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

/// Error state for all operations
class ResetPasswordError extends ResetPasswordState {
  final String message;

  const ResetPasswordError(this.message);

  @override
  List<Object?> get props => [message];
}
