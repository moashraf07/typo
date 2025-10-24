import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/models/previous_work_model.dart';
import '../data/repos/previous_works_repository.dart';

// States
abstract class PreviousWorksState extends Equatable {
  const PreviousWorksState();

  @override
  List<Object?> get props => [];
}

class PreviousWorksInitial extends PreviousWorksState {}

class PreviousWorksLoading extends PreviousWorksState {}

class PreviousWorksLoaded extends PreviousWorksState {
  final List<PreviousWork> previousWorks;

  const PreviousWorksLoaded(this.previousWorks);

  @override
  List<Object?> get props => [previousWorks];
}

class PreviousWorksError extends PreviousWorksState {
  final String message;

  const PreviousWorksError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class PreviousWorksCubit extends Cubit<PreviousWorksState> {
  final PreviousWorksRepository _repository;

  PreviousWorksCubit(this._repository) : super(PreviousWorksInitial());

  Future<void> loadPreviousWorks() async {
    emit(PreviousWorksLoading());

    final result = await _repository.getPreviousWorks();
    
    result.fold(
      (failure) => emit(PreviousWorksError(failure.message)),
      (previousWorks) => emit(PreviousWorksLoaded(previousWorks)),
    );
  }
}
