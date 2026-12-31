import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:dartz/dartz.dart';
import 'package:tbc_screening_app/core/error/failures.dart';
import 'package:tbc_screening_app/data/datasources/screening_local_datasource.dart';
import 'package:tbc_screening_app/data/datasources/screening_remote_datasource.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

class ScreeningRepository {
  final ScreeningRemoteDataSource remoteDataSource;
  final ScreeningLocalDataSource? localDataSource;

  ScreeningRepository(this.remoteDataSource, [this.localDataSource]);

  String get currentUserId => remoteDataSource.currentUserId;

  Stream<Map<String, dynamic>?> watchCurrentUserProfile() =>
      remoteDataSource.watchCurrentUserProfile();

  Future<Either<Failure, ScreeningModel?>> getScreeningById(String id) async {
    try {
      final screening = await remoteDataSource.getScreeningById(id);
      return Right(screening);
    } on ServerFailure catch (e) {
      return Left(ServerFailure(message: e.message));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Firebase error'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Unit>> saveScreeningData(
      ScreeningModel screeningData) async {
    try {
      await remoteDataSource.saveScreeningData(screeningData);
      return const Right(unit);
    } on ServerFailure catch (e) {
      return Left(ServerFailure(message: e.message));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Firebase error'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  /// Attempts to save [screeningData] to Firestore; if offline/unreachable and
  /// [localDataSource] is configured, queues it locally and returns `Right(false)`.
  /// Returns `Right(true)` when saved online immediately.
  Future<Either<Failure, bool>> saveOrQueueScreeningData(
      ScreeningModel screeningData) async {
    try {
      await remoteDataSource.saveScreeningData(screeningData);
      return const Right(true);
    } catch (e) {
      if (localDataSource == null) {
        return Left(ServerFailure(message: e.toString()));
      }
      await localDataSource!.enqueueScreening(screeningData);
      return const Right(false);
    }
  }

  /// Pushes all locally queued screenings to Firestore, removing each entry
  /// only after remote confirmation. Returns the number of synced records.
  Future<int> syncPendingScreenings() async {
    final local = localDataSource;
    if (local == null) return 0;

    final pending = await local.getPendingQueue();
    int syncedCount = 0;
    for (final item in pending) {
      try {
        await remoteDataSource.saveScreeningData(item.screening);
        await local.removeQueuedItem(item.key);
        syncedCount++;
      } catch (_) {
        // Keep remaining items in queue for the next sync attempt.
        break;
      }
    }
    return syncedCount;
  }

  Future<void> saveDraft(Map<String, dynamic> draft) async {
    await localDataSource?.saveDraft(draft);
  }

  Future<Map<String, dynamic>?> loadDraft() async {
    return await localDataSource?.loadDraft();
  }

  Future<void> clearDraft() async {
    await localDataSource?.clearDraft();
  }

  Future<int> getPendingCount() async {
    return await localDataSource?.getPendingCount() ?? 0;
  }

  Future<Either<Failure, Unit>> updateScreeningStatus(
    String id,
    String status,
  ) async {
    try {
      await remoteDataSource.updateScreeningStatus(id, status);
      return const Right(unit);
    } on ServerFailure catch (e) {
      return Left(ServerFailure(message: e.message));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Firebase error'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  Future<Either<Failure, Unit>> deleteScreening(String id) async {
    try {
      await remoteDataSource.deleteScreening(id);
      return const Right(unit);
    } on ServerFailure catch (e) {
      return Left(ServerFailure(message: e.message));
    } on FirebaseException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Firebase error'));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
