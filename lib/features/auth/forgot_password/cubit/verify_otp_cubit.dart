import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repos/verify_otp_repository.dart';
import 'verify_otp_state.dart';

class VerifyOtpCubit extends Cubit<VerifyOtpState> {
  final VerifyOtpRepository _repository;

  VerifyOtpCubit(this._repository) : super(VerifyOtpInitial());

  Future<void> verifyOtp(String phone, String otp) async {
    emit(VerifyOtpLoading());
    print('Verifying OTP for phone: $phone'); // Debug log

    final result = await _repository.verifyOtp(phone, otp);
    result.fold(
      (failure) {
        print('OTP verification failed: ${failure.message}'); // Debug log
        emit(VerifyOtpError(failure.message));
      },
      (data) {
        print('OTP verification successful'); // Debug log
        emit(VerifyOtpSuccess());
      },
    );
  }
}
