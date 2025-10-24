import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/repos/signup_repository.dart';
import '../data/models/signup_request_model.dart';

part 'sign_up_state.dart';

class SignupCubit extends Cubit<SignupState> {
  final SignupRepository _signupRepository;

  SignupCubit(this._signupRepository) : super(SignupInitial());

  Future<void> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(SignupLoading());

    final signupRequest = SignupRequestModel(
      name: name,
      email: email,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    final result = await _signupRepository.signup(signupRequest);

    result.fold(
      (failure) {
        SignupErrorType errorType = SignupErrorType.unknown;
        
        // Determine error type based on message or status
        if (failure.message.contains('البريد الإلكتروني مستخدم')) {
          errorType = SignupErrorType.emailExists;
        } else if (failure.message.contains('رقم الهاتف مستخدم')) {
          errorType = SignupErrorType.phoneExists;
        } else if (failure.message.contains('اتصال')) {
          errorType = SignupErrorType.networkError;
        }

        emit(SignupError(message: failure.message, type: errorType));
      },
      (data) {
        emit(SignupSuccess(
          userData: data,
          phone: phone, // Pass the phone number for OTP verification
        ));
      },
    );
  }
}
