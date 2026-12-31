import 'package:tbc_screening_app/data/datasources/firebase_service.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';

/// Repository encapsulating Admin CMS (`tb_info`), user/examiner management,
/// and batch screening status updates.
class AdminRepository {
  final FirebaseService firebaseService;

  const AdminRepository(this.firebaseService);

  /// Updates an existing `tb_info` document (basic info or FAQ).
  Future<void> updateTbInfo({
    required String id,
    required String title,
    required String category,
    required String type,
    required String rawContent,
    String? imageUrl,
  }) async {
    final trimmed = rawContent.trim();
    final dynamic content = type == 'list'
        ? trimmed.split('\n').where((e) => e.trim().isNotEmpty).toList()
        : trimmed;

    await firebaseService.getPublicCollection('tb_info').doc(id).update({
      'category': category,
      'title': title.trim(),
      'content': content,
      'type': type,
      if (imageUrl != null) 'image_url': imageUrl.trim(),
      if (imageUrl != null) 'imageUrl': imageUrl.trim(),
    });
  }

  /// Deletes a `tb_info` document by ID.
  Future<void> deleteTbInfo(String id) async {
    await firebaseService.getPublicCollection('tb_info').doc(id).delete();
  }

  /// Fetches all registered users/examiners along with their document IDs.
  Future<List<({String id, UserModel user})>> fetchAllUsers() async {
    final snapshot = await firebaseService.getPublicCollection('users').get();
    final result = <({String id, UserModel user})>[];
    for (final doc in snapshot.docs) {
      try {
        result.add((id: doc.id, user: UserModel.fromJson(doc.data())));
      } catch (_) {
        // Skip malformed user records safely.
      }
    }
    result.sort(
      (a, b) => a.user.name.toLowerCase().compareTo(b.user.name.toLowerCase()),
    );
    return result;
  }

  /// Fetches all Puskesmas options for user assignment dropdowns.
  Future<List<PuskesmasModel>> fetchAllPuskesmas() async {
    final snapshot =
        await firebaseService.getPublicCollection('puskesmas').get();
    return snapshot.docs
        .map((doc) => PuskesmasModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Fetches all Desa options for user assignment dropdowns.
  Future<List<DesaModel>> fetchAllDesa() async {
    final snapshot = await firebaseService.getPublicCollection('desa').get();
    return snapshot.docs
        .map((doc) => DesaModel.fromJson({'id': doc.id, ...doc.data()}))
        .toList();
  }

  /// Updates a user's role, Puskesmas, and Desa assignment.
  Future<void> updateUserAssignment({
    required String uid,
    required String role,
    required String puskesmas,
    required String alamat,
  }) async {
    await firebaseService.getPublicCollection('users').doc(uid).update({
      'role': role,
      'puskesmas': puskesmas,
      'alamat': alamat,
    });
  }

  /// Updates `status` across multiple screening documents using Firestore batches.
  Future<void> batchUpdateScreeningStatus({
    required List<String> screeningIds,
    required String status,
  }) async {
    final validIds = screeningIds.where((id) => id.trim().isNotEmpty).toList();
    if (validIds.isEmpty) return;

    final collection = firebaseService.getPublicCollection('screenings');
    // Firestore WriteBatch supports up to 500 operations per commit.
    const int chunkSize = 450;
    for (int i = 0; i < validIds.length; i += chunkSize) {
      final end = (i + chunkSize).clamp(0, validIds.length);
      final chunk = validIds.sublist(i, end);
      final batch = firebaseService.firestore.batch();
      for (final id in chunk) {
        batch.update(collection.doc(id), {'status': status.trim()});
      }
      await batch.commit();
    }
  }
}
