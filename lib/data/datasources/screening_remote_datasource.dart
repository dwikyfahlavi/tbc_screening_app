import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';

import '../../core/error/failures.dart';
import 'firebase_service.dart';

abstract class ScreeningRemoteDataSource {
  Future<Unit> saveScreeningData(ScreeningModel screeningData);
  Future<ScreeningModel?> getScreeningById(String id);
  Future<Unit> updateScreeningStatus(String id, String status);
  Future<Unit> deleteScreening(String id);
  Stream<Map<String, dynamic>?> watchCurrentUserProfile();
  String get currentUserId;
}

class ScreeningRemoteDataSourceImpl implements ScreeningRemoteDataSource {
  final FirebaseService firebaseService;

  ScreeningRemoteDataSourceImpl(this.firebaseService);

  @override
  String get currentUserId => firebaseService.userId;

  @override
  Stream<Map<String, dynamic>?> watchCurrentUserProfile() {
    return firebaseService
        .getUserCollection()
        .snapshots()
        .map((snapshot) => snapshot.data());
  }

  @override
  Future<ScreeningModel?> getScreeningById(String id) async {
    try {
      final doc =
          await firebaseService.getPublicCollection('screenings').doc(id).get();
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return ScreeningModel.fromJson(data, doc.id);
    } on FirebaseException catch (e) {
      throw ServerFailure(message: e.message ?? 'Firebase error occurred');
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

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

  @override
  Future<Unit> updateScreeningStatus(String id, String status) async {
    try {
      await firebaseService
          .getPublicCollection('screenings')
          .doc(id)
          .update({'status': status});
      return unit;
    } on FirebaseException catch (e) {
      throw ServerFailure(message: e.message ?? 'Firebase error occurred');
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  @override
  Future<Unit> deleteScreening(String id) async {
    try {
      await firebaseService
          .getPublicCollection('screenings')
          .doc(id)
          .delete();
      return unit;
    } on FirebaseException catch (e) {
      throw ServerFailure(message: e.message ?? 'Firebase error occurred');
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }
}
