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

  Future<Either<Failure, ScreeningModel?>> fetchScreeningById(String id) {
    return repository.getScreeningById(id);
  }

  Future<void> submitScreeningForm(ScreeningModel screeningData) async {
    emit(ScreeningLoading());
    final result = await repository.saveOrQueueScreeningData(screeningData);
    await result.fold(
      (failure) async => emit(ScreeningError(failure.properties.first.toString())),
      (syncedOnline) async {
        await repository.clearDraft();
        if (syncedOnline) {
          emit(ScreeningSuccess());
        } else {
          final pending = await repository.getPendingCount();
          emit(ScreeningQueuedOffline(pending));
        }
      },
    );
  }

  Future<void> syncPendingScreenings() async {
    final synced = await repository.syncPendingScreenings();
    final remaining = await repository.getPendingCount();
    emit(ScreeningSyncComplete(syncedCount: synced, remainingCount: remaining));
  }

  Future<void> saveDraft(Map<String, dynamic> draft) =>
      repository.saveDraft(draft);

  Future<Map<String, dynamic>?> loadDraft() => repository.loadDraft();

  Future<void> clearDraft() => repository.clearDraft();

  Future<int> getPendingCount() => repository.getPendingCount();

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
