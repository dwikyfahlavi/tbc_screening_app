import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class FirebaseService {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  final Uuid uuid;

  FirebaseService({required this.firestore, required this.auth})
      : uuid = const Uuid();

  // Get current user ID
  String get userId {
    // Use auth.currentUser.uid if authenticated, otherwise generate a random UUID
    return auth.currentUser?.uid ?? uuid.v4();
  }

  // Get collection path for User data
  DocumentReference<Map<String, dynamic>> getUserCollection() {
    return firestore.collection('users').doc(userId);
  }

  // Get collection path for public data (if needed for shared data)
  CollectionReference<Map<String, dynamic>> getPublicCollection(
      String collectionName) {
    return firestore.collection(collectionName);
  }
}
