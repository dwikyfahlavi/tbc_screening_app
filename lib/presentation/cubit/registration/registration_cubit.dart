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
      final puskesmasList = querySnapshot.docs
          .map((doc) => PuskesmasModel.fromJson(doc.data(), doc.id))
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

    emit(currentState.copyWith(
      selectedPuskesmas: puskesmasName,
      desaList: [],
      isLoadingDesa: true,
      clearSelectedDesa: true,
      clearSubmitError: true,
    ));

    try {
      final querySnapshot = await firebaseService
          .getPublicCollection('desa')
          .where('puskesmas', isEqualTo: puskesmasName)
          .get();

      final desaList = querySnapshot.docs
          .map((doc) => DesaModel.fromJson({'id': doc.id, ...doc.data()}))
          .toList();

      final updatedState = state;
      if (updatedState is! RegistrationPuskesmasLoaded) return;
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

    emit(currentState.copyWith(
      selectedDesa: desaName,
      clearSubmitError: true,
    ));
  }

  /// Registers a new examiner account in Firebase Auth and creates their
  /// corresponding profile document in Firestore.
  Future<void> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final currentState = state;
    if (currentState is! RegistrationPuskesmasLoaded) return;

    final selectedPuskesmas = currentState.selectedPuskesmas;
    final selectedDesa = currentState.selectedDesa;
    if (selectedPuskesmas == null || selectedDesa == null) {
      emit(currentState.copyWith(
        submitError: 'Pilih Puskesmas dan Desa terlebih dahulu.',
      ));
      return;
    }

    emit(currentState.copyWith(
      isSubmitting: true,
      clearSubmitError: true,
      isRegistered: false,
    ));

    try {
      final credential =
          await firebaseService.auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid == null) {
        throw StateError('Gagal mendapatkan ID pengguna.');
      }

      await firebaseService.getPublicCollection('users').doc(uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'puskesmas': selectedPuskesmas,
        'alamat': selectedDesa,
        'role': 'examiner',
        'createdAt': FieldValue.serverTimestamp(),
      });

      final latest = state;
      if (latest is! RegistrationPuskesmasLoaded) return;
      emit(latest.copyWith(isSubmitting: false, isRegistered: true));
    } on FirebaseAuthException catch (e) {
      final latest = state;
      if (latest is! RegistrationPuskesmasLoaded) return;
      emit(latest.copyWith(
        isSubmitting: false,
        submitError: e.message ?? 'Registrasi gagal.',
      ));
    } catch (e) {
      final latest = state;
      if (latest is! RegistrationPuskesmasLoaded) return;
      emit(latest.copyWith(
        isSubmitting: false,
        submitError: 'Terjadi kesalahan. Silakan coba lagi.',
      ));
    }
  }
}
