import 'package:flutter_bloc/flutter_bloc.dart';

import '../repositories/verify_otp_repository.dart';

// States
abstract class VerifyOtpState {}

class VerifyOtpInitial extends VerifyOtpState {}

class VerifyOtpLoading extends VerifyOtpState {}

class VerifyOtpSuccess extends VerifyOtpState {}

class ResendOtpSuccess extends VerifyOtpState {
  final String message;
  ResendOtpSuccess(this.message);
}

class VerifyOtpError extends VerifyOtpState {
  final String message;
  VerifyOtpError(this.message);
}

// Cubit
class VerifyOtpCubit extends Cubit<VerifyOtpState> {
  final VerifyOtpRepository repository;

  VerifyOtpCubit({required this.repository}) : super(VerifyOtpInitial());

  Future<void> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    emit(VerifyOtpLoading());
    try {
      await repository.verifyOtp(
        phone: phone,
        otp: otp,
      );
      emit(VerifyOtpSuccess());
    } catch (e) {
      emit(VerifyOtpError(e.toString()));
    }
  }

  Future<void> resendOtp({
    required String phone,
  }) async {
    emit(VerifyOtpLoading());
    try {
      final message = await repository.resendOtp(phone: phone);
      emit(ResendOtpSuccess(message));
    } catch (e) {
      emit(VerifyOtpError(e.toString()));
    }
  }
}
