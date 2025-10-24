import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:real_state_app/core/api/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../models/booking_model.dart';

class BookingRepository {
  final Dio dio;

  BookingRepository({required this.dio});

  Future<Either<Failure, List<BookingModel>>> getBookings() async {
    try {
      final response = await dio.get('https://estates.arabcomputeresa.com/api/newprojects'
        ,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.data == null) {
        return Left(ServerFailure(message: 'No data received from server'));
      }

      final responseData = response.data as Map<String, dynamic>;
      if (!responseData.containsKey('data')) {
        return Left(ServerFailure(message: 'Invalid response format'));
      }

      final bookingsList = responseData['data'] as List;
      final List<BookingModel> bookings = bookingsList
          .map((booking) => BookingModel.fromJson(booking))
          .toList();

      return Right(bookings);
    } on DioException catch (e) {
      return Left(ServerFailure(
        message: e.response?.data?['message'] ?? 'Failed to load bookings',
      ));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, bool>> createBooking({
    required int projectId,
    required String date,
    required String time,
    String? notes,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.myProjects,
        data: {
          'project_id': projectId,
          'booking_date': date,
          'booking_time': time,
          if (notes != null) 'notes': notes,
        },
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return const Right(true);
      }

      return Left(ServerFailure(
        message: response.data?['message'] ?? 'Failed to create booking',
      ));
    } on DioException catch (e) {
      return Left(ServerFailure(
        message: e.response?.data?['message'] ?? 'Failed to create booking',
      ));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, bool>> cancelBooking(int bookingId) async {
    try {
      final response = await dio.delete(
        '${ApiConstants.myProjects}/$bookingId',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return const Right(true);
      }

      return Left(ServerFailure(
        message: response.data?['message'] ?? 'Failed to cancel booking',
      ));
    } on DioException catch (e) {
      return Left(ServerFailure(
        message: e.response?.data?['message'] ?? 'Failed to cancel booking',
      ));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}