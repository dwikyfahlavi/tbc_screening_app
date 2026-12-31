import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/data/datasources/firebase_service.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  FirebaseService firebaseService = FirebaseService(
    firestore: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
  );
  DashboardCubit() : super(DashboardInitial());

  UserModel? user;

  initData() async {
    emit(DashboardLoading());
    DesaModel? desaInfo;
    PuskesmasModel? puskesmasInfo;
    List<DesaModel>? listDesaInfo;
    List<PuskesmasModel>? listPuskesmas;
    List<ScreeningModel> screeningData = [];
    user = await fetchUserData();
    final currentUser = user;
    if (currentUser == null) return; // Error already emitted.

    screeningData = await fetchScreeningData(currentUser);
    if (currentUser.role == 'admin') {
      // Admin is not bound to a single desa/puskesmas.
      listDesaInfo = await fetchAllDesaInfo();
      listPuskesmas = await fetchAllPuskesmas();
    } else {
      desaInfo = await fetchDesaInfo(currentUser);
      puskesmasInfo = await fetchPuskesmasInfo(currentUser);
    }
    emit(DashboardSuccess(screeningData, desaInfo, user, puskesmasInfo,
        listDesaInfo, listPuskesmas));
  }

  Future<UserModel?> fetchUserData() async {
    try {
      final user = firebaseService.auth.currentUser;
      if (user == null) {
        throw Exception('No user is currently logged in');
      }
      final userDoc = await firebaseService
          .getPublicCollection('users')
          .doc(user.uid)
          .get();
      if (!userDoc.exists) {
        throw Exception('User data not found');
      }
      return UserModel.fromJson(userDoc.data()!);
    } catch (e) {
      emit(DashboardError(e.toString()));
      return null;
    }
  }

  Future<DesaModel?> fetchDesaInfo(UserModel user) async {
    try {
      final collectionRef = firebaseService.getPublicCollection('desa').where(
            'name',
            isEqualTo: user.alamat,
          );
      final querySnapshot = await collectionRef.get();
      if (querySnapshot.docs.isEmpty) {
        throw Exception('Desa data not found for ${user.alamat}');
      }
      return DesaModel.fromJson(querySnapshot.docs.first.data());
    } catch (e) {
      emit(DashboardError(e.toString()));
      return null;
    }
  }

  Future<PuskesmasModel?> fetchPuskesmasInfo(UserModel user) async {
    try {
      if (user.puskesmas == null || user.puskesmas!.isEmpty) return null;
      final collectionRef =
          firebaseService.getPublicCollection('puskesmas').where(
                'name',
                isEqualTo: user.puskesmas,
              );
      final querySnapshot = await collectionRef.get();
      if (querySnapshot.docs.isEmpty) {
        return null;
      }
      return PuskesmasModel.fromJson(
          querySnapshot.docs.first.data(), querySnapshot.docs.first.id);
    } catch (e) {
      return null;
    }
  }

  Future<List<DesaModel>?> fetchAllDesaInfo() async {
    try {
      final collectionRef = firebaseService.getPublicCollection('desa');
      final querySnapshot = await collectionRef.get();
      return querySnapshot.docs
          .map((doc) => DesaModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      emit(DashboardError(e.toString()));
      return null;
    }
  }

  Future<List<PuskesmasModel>?> fetchAllPuskesmas() async {
    try {
      final collectionRef = firebaseService.getPublicCollection('puskesmas');
      final querySnapshot = await collectionRef.get();
      return querySnapshot.docs
          .map((doc) => PuskesmasModel.fromJson(doc.data(), doc.id))
          .toList();
    } catch (e) {
      emit(DashboardError(e.toString()));
      return null;
    }
  }

  Future<List<ScreeningModel>> fetchScreeningData(UserModel user) async {
    try {
      final collectionRef = user.role == 'admin'
          ? firebaseService.getPublicCollection('screenings')
          : firebaseService.getPublicCollection('screenings').where(
                'desa',
                isEqualTo: user.alamat,
              );
      final querySnapshot = await collectionRef.get();
      // Parse each document independently so a single malformed document
      // does not discard the entire result set.
      final result = <ScreeningModel>[];
      for (final doc in querySnapshot.docs) {
        try {
          result.add(ScreeningModel.fromJson(doc.data(), doc.id));
        } catch (e) {
          debugPrint('Skipping malformed screening ${doc.id}: $e');
        }
      }
      return result;
    } catch (e) {
      debugPrint('fetchScreeningData failed: $e');
      emit(DashboardError(e.toString()));
      return [];
    }
  }

  /// Called when the admin selects a Puskesmas filter.
  /// Filters the screening data and updates the desa dropdown.
  void filterByPuskesmas(String? puskesmasName) {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;

    if (puskesmasName == null || puskesmasName.isEmpty) {
      // Reset filter — show all
      emit(currentState.copyWith(
        clearPuskesmas: true,
        clearDesa: true,
        filteredDesaList: currentState.listDesaInfo ?? [],
        filteredScreeningData: currentState.screeningData,
      ));
      return;
    }

    // Filter desa list by selected puskesmas
    final filteredDesa = (currentState.listDesaInfo ?? [])
        .where((d) => d.puskesmas == puskesmasName)
        .toList();

    // Filter screenings by puskesmas
    final filteredScreenings = currentState.screeningData
        .where((s) => s.puskesmas == puskesmasName)
        .toList();

    emit(currentState.copyWith(
      selectedPuskesmas: puskesmasName,
      clearDesa: true,
      filteredDesaList: filteredDesa,
      filteredScreeningData: filteredScreenings,
    ));
  }

  /// Called when the admin selects a Desa filter (after Puskesmas is selected).
  /// Further filters the screening data by the chosen Desa.
  void filterByDesa(String? desaName) {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;

    if (desaName == null || desaName.isEmpty) {
      // Reset desa filter, keep puskesmas filter
      if (currentState.selectedPuskesmas != null) {
        filterByPuskesmas(currentState.selectedPuskesmas);
      }
      return;
    }

    // Start from puskesmas-filtered data if puskesmas is selected
    List<ScreeningModel> baseScreenings;
    if (currentState.selectedPuskesmas != null) {
      baseScreenings = currentState.screeningData
          .where((s) => s.puskesmas == currentState.selectedPuskesmas)
          .toList();
    } else {
      baseScreenings = currentState.screeningData;
    }

    final filteredScreenings =
        baseScreenings.where((s) => s.desa == desaName).toList();

    emit(currentState.copyWith(
      selectedDesa: desaName,
      filteredScreeningData: filteredScreenings,
    ));
  }

  /// Resets all filters.
  void resetFilters() {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;

    emit(currentState.copyWith(
      clearPuskesmas: true,
      clearDesa: true,
      filteredDesaList: currentState.listDesaInfo ?? [],
      filteredScreeningData: currentState.screeningData,
    ));
  }

  /// Returns true if the screening has any TBC symptom recorded (adult symptoms).
  bool _hasSymptoms(ScreeningModel s) {
    return s.cough ||
        s.weightLoss ||
        s.unexplainedFever ||
        s.bodyWeakness ||
        s.nightSweats ||
        s.shortnessOfBreath ||
        s.swollenLymphNodes;
  }

  /// Returns true if the screening has any contact history with TBC.
  bool _hasContact(ScreeningModel s) {
    return s.contactHistoryTBC || s.contactHistoryTBCRO;
  }

  Map<String, int> getScreeningStatusCounts(List<ScreeningModel> screenings) {
    int suspected = 0;
    int notSuspected = 0;
    int contactWithSymptoms = 0;
    int contactWithoutSymptoms = 0;
    for (var screening in screenings) {
      if (screening.suspectedTBC) {
        suspected++;
      } else {
        notSuspected++;
      }

      // Contact-based categorization
      if (_hasContact(screening)) {
        if (_hasSymptoms(screening)) {
          contactWithSymptoms++;
        } else {
          contactWithoutSymptoms++;
        }
      }
    }
    return {
      'Suspected TBC': suspected,
      'Not Suspected TBC': notSuspected,
      'Contact With Symptoms': contactWithSymptoms,
      'Contact Without Symptoms': contactWithoutSymptoms,
    };
  }
}
