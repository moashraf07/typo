import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/booking_repository.dart';

// States
abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingsLoaded extends BookingState {
  final List<BookingModel> bookings;

  const BookingsLoaded(this.bookings);

  @override
  List<Object?> get props => [bookings];
}

class BookingError extends BookingState {
  final String message;

  const BookingError(this.message);

  @override
  List<Object?> get props => [message];
}

class BookingSuccess extends BookingState {
  final String message;

  const BookingSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class BookingCubit extends Cubit<BookingState> {
  final BookingRepository _repository;

  BookingCubit(this._repository) : super(BookingInitial());

  Future<void> loadBookings() async {
    emit(BookingLoading());

    final result = await _repository.getBookings();
    
    result.fold(
      (failure) => emit(BookingError(failure.message)),
      (bookings) => emit(BookingsLoaded(bookings)),
    );
  }

  Future<void> createBooking({
    required int projectId,
    required String date,
    required String time,
    String? notes,
  }) async {
    emit(BookingLoading());

    final result = await _repository.createBooking(
      projectId: projectId,
      date: date,
      time: time,
      notes: notes,
    );

    result.fold(
      (failure) => emit(BookingError(failure.message)),
      (success) {
        emit(const BookingSuccess('تم حجز الموعد بنجاح'));
        loadBookings(); // Reload bookings after successful creation
      },
    );
  }

  Future<void> cancelBooking(int bookingId) async {
    emit(BookingLoading());

    final result = await _repository.cancelBooking(bookingId);

    result.fold(
      (failure) => emit(BookingError(failure.message)),
      (success) {
        emit(const BookingSuccess('تم إلغاء الحجز بنجاح'));
        loadBookings(); // Reload bookings after successful cancellation
      },
    );
  }
}