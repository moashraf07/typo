part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final UserModel user;
  final String message;
  final String token;

  const AuthSuccess({
    required this.user,
    required this.message,
    required this.token,
  });

  @override
  List<Object?> get props => [user, message, token];
}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}

class EmailVerified extends AuthState {
  const EmailVerified();
}

class OtpSent extends AuthState {
  const OtpSent();
}

class OtpConfirmed extends AuthState {
  const OtpConfirmed();
}

class PasswordReset extends AuthState {
  const PasswordReset();
}
