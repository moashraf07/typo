part of 'sign_up_cubit.dart';

abstract class SignupState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SignupInitial extends SignupState {}

class SignupLoading extends SignupState {}

class SignupSuccess extends SignupState {
  final Map<String, dynamic> userData;
  final String phone;

  SignupSuccess({required this.userData, required this.phone});

  @override
  List<Object?> get props => [userData, phone];
}

class SignupError extends SignupState {
  final String message;
  final SignupErrorType? type;

  SignupError({required this.message, this.type});

  @override
  List<Object?> get props => [message, type];
}

enum SignupErrorType {
  emailExists,
  phoneExists,
  networkError,
  invalidInput,
  unknown
}
