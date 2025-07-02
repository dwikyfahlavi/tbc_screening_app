import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart'; // For Either
import 'package:tbc_screening_app/data/models/screening_model.dart';

import '../../core/error/failures.dart';
import 'firebase_service.dart';

abstract class ScreeningRemoteDataSource {
  Future<Unit> saveScreeningData(ScreeningModel screeningData);
  // Future<List<ScreeningModel>> getScreeningData(); // Uncomment if needed later
}

class ScreeningRemoteDataSourceImpl implements ScreeningRemoteDataSource {
  final FirebaseService firebaseService;

  ScreeningRemoteDataSourceImpl(this.firebaseService);

  @override
  Future<Unit> saveScreeningData(ScreeningModel screeningData) async {
    try {
      final collectionRef = firebaseService.getPublicCollection('screenings');
      await collectionRef.add(screeningData.toJson());
      return unit;
    } on FirebaseException catch (e) {
      throw ServerFailure(message: e.message ?? 'Firebase error occurred');
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  // @override
  // Future<List<ScreeningModel>> getScreeningData() async {
  //   try {
  //     final collectionRef = firebaseService.getPrivateCollection('screenings');
  //     final querySnapshot = await collectionRef.get();
  //     return querySnapshot.docs.map((doc) => ScreeningModel.fromJson(doc.data())).toList();
  //   } on FirebaseException catch (e) {
  //     throw ServerFailure(message: e.message ?? 'Firebase error occurred');
  //   } catch (e) {
  //     throw ServerFailure(message: e.toString());
  //   }
  // }
}
