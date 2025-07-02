import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/data/repositories/screening_repository.dart';

import '../../data/models/screening_model.dart'; // Now using ScreeningModel directly
import 'screening_state.dart';

class ScreeningCubit extends Cubit<ScreeningState> {
  // Directly use the repository
  final ScreeningRepository repository;

  ScreeningCubit(this.repository)
      : super(ScreeningInitial()); // Constructor now takes ScreeningRepository

  // Accepts ScreeningModel directly
  Future<void> submitScreeningForm(ScreeningModel screeningData) async {
    emit(ScreeningLoading());
    final result = await repository
        .saveScreeningData(screeningData); // Call repository directly
    result.fold(
      (failure) => emit(ScreeningError(failure.properties.first.toString())),
      (_) => emit(ScreeningSuccess()),
    );
  }
}
