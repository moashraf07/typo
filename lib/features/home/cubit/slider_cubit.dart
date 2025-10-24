import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/home/data/repositories/slider_repo.dart';
import '../data/models/slider_model.dart';

// States
abstract class SliderState {}

class SliderInitial extends SliderState {}

class SliderLoading extends SliderState {}

class SliderLoaded extends SliderState {
  final List<SliderModel> sliders;

  SliderLoaded(this.sliders);
}

class SliderError extends SliderState {
  final String message;

  SliderError(this.message);
}

// Cubit
class SliderCubit extends Cubit<SliderState> {
  final SliderRepository _repository;

  SliderCubit({SliderRepository? repository})
      : _repository = repository ?? SliderRepository(),
        super(SliderInitial());

  Future<void> loadSliders() async {
    try {
      emit(SliderLoading());
      final sliders = await _repository.getSliders();
      
      if (sliders.isEmpty) {
        emit(SliderError('No sliders available'));
      } else {
        emit(SliderLoaded(sliders));
      }
    } catch (e) {
      emit(SliderError(e.toString()));
    }
  }

  void refresh() {
    loadSliders();
  }
}
