import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;

  AuthCubit({required this.authRepository}) : super(AuthInitial());

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phone,
  }) async {
    emit(AuthLoading());

    final result = await authRepository.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      phone: phone,
    );

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (response) => emit(AuthSuccess(
        user: response.user,
        message: response.message,
        token: response.accessToken ?? '',
      )),
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());

    final result = await authRepository.login(
      email: email,
      password: password,
    );

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (response) => emit(AuthSuccess(
        user: response.user,
        message: response.message,
        token: response.accessToken ?? '',
      )),
    );
  }

  Future<void> logout() async {
    emit(AuthLoading());

    final result = await authRepository.logout();

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(AuthInitial()),
    );
  }

  Future<void> verifyEmail({required String token}) async {
    emit(AuthLoading());

    final result = await authRepository.verifyEmail(token: token);

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(const EmailVerified()),
    );
  }

  Future<void> sendOtp({required String email}) async {
    emit(AuthLoading());

    final result = await authRepository.sendOtp(email: email);

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(const OtpSent()),
    );
  }

  Future<void> confirmOtp({
    required String email,
    required String otp,
  }) async {
    emit(AuthLoading());

    final result = await authRepository.confirmOtp(
      email: email,
      otp: otp,
    );

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(const OtpConfirmed()),
    );
  }

  Future<void> resetPassword({
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(AuthLoading());

    final result = await authRepository.resetPassword(
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    result.fold(
      (failure) => emit(AuthError(message: failure.message)),
      (_) => emit(const PasswordReset()),
    );
  }
}
