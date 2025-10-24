import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/auth/login/data/models/login_response_model.dart';
import '../service/profile_service.dart';

class ProfileState {
  final bool isLoading;
  final User? user;
  final String? error;

  ProfileState({
    this.isLoading = false,
    this.user,
    this.error,
  });

  ProfileState copyWith({
    bool? isLoading,
    User? user,
    String? error,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }
}

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileService _profileService;

  ProfileCubit(this._profileService) : super(ProfileState()) {
    // Load profile automatically when cubit is created
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));
      final user = await _profileService.getUserProfile();
      if (user != null) {
        emit(state.copyWith(
          isLoading: false,
          user: user,
        ));
      } else {
        emit(state.copyWith(
          isLoading: false,
          error: 'User profile not found',
        ));
      }
    } catch (e) {
      print('Error in ProfileCubit: $e');
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to load user profile',
      ));
    }
  }
}
