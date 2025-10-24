import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:real_state_app/features/auth/sign_up/data/repos/signup_repository.dart';

part 'verify_otp_state.dart';

class VerifyOtpCubit extends Cubit<VerifyOtpState> {
  final SignupRepository _signupRepository;

  VerifyOtpCubit(this._signupRepository) : super(VerifyOtpInitial());

  Future<void> verifyOtp(String phone, String otp) async {
    emit(VerifyOtpLoading());

    final result = await _signupRepository.verifyOtp(phone, otp);

    result.fold(
      (failure) => emit(VerifyOtpError(message: failure.message)),
      (data) => emit(VerifyOtpSuccess(data: data)),
    );
  }

  Future<void> resendOtp(String phone) async {
    emit(ResendOtpLoading());

    final result = await _signupRepository.sendOtp(phone);

    result.fold(
      (failure) => emit(ResendOtpError(message: failure.message)),
      (data) => emit(ResendOtpSuccess()),
    );
  }
}