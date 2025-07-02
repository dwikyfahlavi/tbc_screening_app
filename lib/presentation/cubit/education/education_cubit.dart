import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/data/datasources/firebase_service.dart';
import 'package:tbc_screening_app/data/models/tb_info_model.dart';
import 'package:tbc_screening_app/presentation/cubit/education/education_state.dart';

class EducationCubit extends Cubit<EducationState> {
  FirebaseService firebaseService = FirebaseService(
    firestore: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
  );
  EducationCubit() : super(EducationInitial());

// Fetches data from Firestore and populates the sectionData map
  Future<void> fetchTbInfo() async {
    emit(EducationLoading());
    try {
      final collectionRef = firebaseService.getPublicCollection('tb_info');
      final querySnapshot = await collectionRef.get();
      final tbInfo = querySnapshot.docs
          .map((doc) => TbInfo.fromFirestore(doc.data(), doc.id))
          .toList();
      emit(EducationSuccess(tbInfo));
    } catch (e) {
      emit(EducationError(e.toString()));
    }
  }
}
