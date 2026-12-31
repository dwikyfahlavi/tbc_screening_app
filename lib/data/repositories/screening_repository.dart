import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:dartz/dartz.dart';
import 'package:tbc_screening_app/core/error/failures.dart';
import 'package:tbc_screening_app/data/datasources/screening_remote_datasource.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

class ScreeningRepository {
  final ScreeningRemoteDataSource remoteDataSource;

  ScreeningRepository(this.remoteDataSource);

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
}
