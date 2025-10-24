import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/booking_model.dart';
import '../service/booking_service.dart';

class BookingState {
  final bool isLoading;
  final List<BookingProject> projects;
  final String? error;
  final String? successMessage;

  BookingState({
    this.isLoading = false,
    this.projects = const [],
    this.error,
    this.successMessage,
  });

  BookingState copyWith({
    bool? isLoading,
    List<BookingProject>? projects,
    String? error,
    String? successMessage,
  }) {
    return BookingState(
      isLoading: isLoading ?? this.isLoading,
      projects: projects ?? this.projects,
      error: error,
      successMessage: successMessage,
    );
  }
}

class BookingCubit extends Cubit<BookingState> {
  final BookingService _bookingService;

  BookingCubit(this._bookingService) : super(BookingState());

  Future<void> loadBookings() async {
    try {
      emit(state.copyWith(isLoading: true, error: null, successMessage: null));
      final response = await _bookingService.getBookings();
      debugPrint('BookingResponse data: ${response.data}');
      emit(state.copyWith(
        isLoading: false,
        projects: response.data,
      ));
    } catch (e, stackTrace) {
      debugPrint('Error in loadBookings: $e');
      debugPrint('Stack trace: $stackTrace');
      String errorMessage;
      if (e is Exception) {
        errorMessage = e.toString().replaceAll('Exception: ', '');
      } else {
        errorMessage = 'فشل في تحميل المشاريع';
      }
      emit(state.copyWith(
        isLoading: false,
        error: errorMessage,
      ));
    }
  }

  Future<void> createBooking({
    required int projectId,
    required String date,
    required String time,
    String? notes,
  }) async {
    try {
      emit(state.copyWith(isLoading: true, error: null, successMessage: null));
      
      await _bookingService.createBooking(
        projectId: projectId,
        date: date,
        time: time,
        notes: notes,
      );
      
      emit(state.copyWith(
        isLoading: false,
        successMessage: 'تم حجز الموعد بنجاح',
      ));
      
      // Reload bookings after successful creation
      await loadBookings();
    } catch (e) {
      String errorMessage;
      if (e is Exception) {
        errorMessage = e.toString().replaceAll('Exception: ', '');
      } else {
        errorMessage = 'فشل في إنشاء الحجز';
      }
      emit(state.copyWith(
        isLoading: false,
        error: errorMessage,
      ));
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null, successMessage: null));
      
      await _bookingService.cancelBooking(bookingId);
      
      emit(state.copyWith(
        isLoading: false,
        successMessage: 'تم إلغاء الحجز بنجاح',
      ));
      
      // Reload bookings after successful cancellation
      await loadBookings();
    } catch (e) {
      String errorMessage;
      if (e is Exception) {
        errorMessage = e.toString().replaceAll('Exception: ', '');
      } else {
        errorMessage = 'فشل في إلغاء الحجز';
      }
      emit(state.copyWith(
        isLoading: false,
        error: errorMessage,
      ));
    }
  }
}