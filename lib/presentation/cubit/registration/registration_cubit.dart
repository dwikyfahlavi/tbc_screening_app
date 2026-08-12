import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/data/datasources/firebase_service.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/presentation/cubit/registration/registration_state.dart';

class RegistrationCubit extends Cubit<RegistrationState> {
  final FirebaseService firebaseService;

  RegistrationCubit({FirebaseService? firebaseService})
      : firebaseService = firebaseService ??
            FirebaseService(
              firestore: FirebaseFirestore.instance,
              auth: FirebaseAuth.instance,
            ),
        super(RegistrationInitial());

  /// Loads all available Puskesmas from Firestore.
  Future<void> loadPuskesmas() async {
    emit(RegistrationLoading());
    try {
      final querySnapshot =
          await firebaseService.getPublicCollection('puskesmas').get();
      for (var i in querySnapshot.docs) {
        print(i.data());
      }
      final puskesmasList = querySnapshot.docs
          .map((doc) => PuskesmasModel.fromJson(doc.data()))
          .toList();

      emit(RegistrationPuskesmasLoaded(puskesmasList: puskesmasList));
    } catch (e) {
      emit(RegistrationError('Gagal memuat data Puskesmas: ${e.toString()}'));
    }
  }

  /// Called when a Puskesmas is selected. Fetches the Desa list
  /// filtered by the selected Puskesmas.
  Future<void> selectPuskesmas(String puskesmasName) async {
    final currentState = state;
    if (currentState is! RegistrationPuskesmasLoaded) return;

    // Emit loading state for desa dropdown
    emit(currentState.copyWith(
      selectedPuskesmas: puskesmasName,
      desaList: [],
      isLoadingDesa: true,
      clearSelectedDesa: true,
    ));

    try {
      final querySnapshot = await firebaseService
          .getPublicCollection('desa')
          .where('puskesmas', isEqualTo: puskesmasName)
          .get();

      final desaList = querySnapshot.docs
          .map((doc) => DesaModel.fromJson(doc.data()))
          .toList();

      final updatedState = state as RegistrationPuskesmasLoaded;
      emit(updatedState.copyWith(
        desaList: desaList,
        isLoadingDesa: false,
      ));
    } catch (e) {
      emit(RegistrationError('Gagal memuat data Desa: ${e.toString()}'));
    }
  }

  /// Called when a Desa is selected.
  void selectDesa(String desaName) {
    final currentState = state;
    if (currentState is! RegistrationPuskesmasLoaded) return;

    emit(currentState.copyWith(selectedDesa: desaName));
  }
}
