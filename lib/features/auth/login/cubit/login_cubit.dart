import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:real_state_app/features/auth/data/repositories/auth_repository.dart';
import '../../../../core/helpers/shared_preferences_helper.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;
  
  LoginCubit({required AuthRepository authRepository}) 
    : _authRepository = authRepository,
      super(LoginInitial());

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(LoginLoading());
    
    final result = await _authRepository.login(
      email: email,
      password: password,
    );

    result.fold(
      (failure) => emit(LoginError(message: failure.message)),
      (response) async {
        // Save user session data
        await SharedPreferencesHelper.saveUserSession(response);
        
        emit(LoginSuccess(
          message: response.message,
          token: response.accessToken ?? '',
        ));
      },
    );
  }
}
