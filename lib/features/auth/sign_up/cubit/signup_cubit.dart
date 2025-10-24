import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/models/signup_request_model.dart';
import '../data/repos/signup_repository.dart';

part 'signup_state.dart';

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
    print('Starting signup process...'); // Debug print
    emit(SignupLoading());

    final signupRequest = SignupRequestModel(
      name: name,
      email: email,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    final result = await _signupRepository.signup(signupRequest);

    print('Signup API response received'); // Debug print
    result.fold(
      (failure) {
        print('Signup failed: ${failure.message}'); // Debug print
        emit(SignupError(failure.message));
      },
      (data) {
        print('Signup successful: $data'); // Debug print
        emit(SignupSuccess(data));
      },
    );
  }
}
