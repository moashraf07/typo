import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/api/api_constants.dart';
import '../models/auth_response_model.dart';

class AuthRepository {
  final ApiService apiService;

  AuthRepository({required this.apiService});

  Future<Either<Failure, AuthResponseModel>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phone,
  }) async {
    try {
      final result = await apiService.post(
        ApiConstants.register,
        body: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'phone': phone,
        },
      );

      return result.fold(
        (failure) => Left(failure),
        (data) => Right(AuthResponseModel.fromJson(data)),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, AuthResponseModel>> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await apiService.post(
        ApiConstants.login,
        body: {
          'email': email,
          'password': password,
        },
      );

      return result.fold(
        (failure) => Left(failure),
        (data) => Right(AuthResponseModel.fromJson(data)),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, bool>> logout() async {
    try {
      final result = await apiService.post(ApiConstants.logout);

      return result.fold(
        (failure) => Left(failure),
        (data) => const Right(true),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, bool>> verifyEmail({
    required String token,
  }) async {
    try {
      final result = await apiService.post(
        ApiConstants.verify,
        body: {'token': token},
      );

      return result.fold(
        (failure) => Left(failure),
        (data) => const Right(true),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, bool>> sendOtp({
    required String email,
  }) async {
    try {
      final result = await apiService.post(
        ApiConstants.sendOtp,
        body: {'email': email},
      );

      return result.fold(
        (failure) => Left(failure),
        (data) => const Right(true),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, bool>> confirmOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final result = await apiService.post(
        ApiConstants.confirmOtp,
        body: {
          'email': email,
          'otp': otp,
        },
      );

      return result.fold(
        (failure) => Left(failure),
        (data) => const Right(true),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, bool>> resetPassword({
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final result = await apiService.post(
        ApiConstants.resetPassword,
        body: {
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      return result.fold(
        (failure) => Left(failure),
        (data) => const Right(true),
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
