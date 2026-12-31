import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/core/error/failures.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/repositories/screening_repository.dart';

import 'screening_state.dart';

class ScreeningCubit extends Cubit<ScreeningState> {
  final ScreeningRepository repository;

  ScreeningCubit(this.repository) : super(ScreeningInitial());

  String get currentUserId => repository.currentUserId;

  Stream<Map<String, dynamic>?> watchCurrentUserProfile() =>
      repository.watchCurrentUserProfile();

  Future<void> submitScreeningForm(ScreeningModel screeningData) async {
    emit(ScreeningLoading());
    final result = await repository.saveScreeningData(screeningData);
    result.fold(
      (failure) => emit(ScreeningError(failure.properties.first.toString())),
      (_) => emit(ScreeningSuccess()),
    );
  }

  Future<Either<Failure, Unit>> updateScreeningStatus(
    String id,
    String status,
  ) {
    return repository.updateScreeningStatus(id, status);
  }

  Future<Either<Failure, Unit>> deleteScreening(String id) {
    return repository.deleteScreening(id);
  }
}
