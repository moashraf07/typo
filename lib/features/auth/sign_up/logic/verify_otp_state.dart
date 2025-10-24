part of 'verify_otp_cubit.dart';

abstract class VerifyOtpState extends Equatable {
  @override
  List<Object?> get props => [];
}

class VerifyOtpInitial extends VerifyOtpState {}

class VerifyOtpLoading extends VerifyOtpState {}

class VerifyOtpSuccess extends VerifyOtpState {
  final Map<String, dynamic> data;

  VerifyOtpSuccess({required this.data});

  @override
  List<Object?> get props => [data];
}

class VerifyOtpError extends VerifyOtpState {
  final String message;

  VerifyOtpError({required this.message});

  @override
  List<Object?> get props => [message];
}

class ResendOtpLoading extends VerifyOtpState {}

class ResendOtpSuccess extends VerifyOtpState {}

class ResendOtpError extends VerifyOtpState {
  final String message;

  ResendOtpError({required this.message});

  @override
  List<Object?> get props => [message];
}
