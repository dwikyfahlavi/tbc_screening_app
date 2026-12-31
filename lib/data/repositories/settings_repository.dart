import 'package:cloud_firestore/cloud_firestore.dart' show SetOptions;
import 'package:tbc_screening_app/data/datasources/firebase_service.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';

/// Repository encapsulating profile updates, screening target configuration,
/// and TB education content creation for `SettingsPage`.
class SettingsRepository {
  final FirebaseService firebaseService;

  const SettingsRepository(this.firebaseService);

  /// Fetches the current authenticated user's profile (`name` and `email`).
  Future<({String name, String email})?> fetchCurrentUserProfile() async {
    final user = firebaseService.auth.currentUser;
    if (user == null) return null;

    final doc =
        await firebaseService.getPublicCollection('users').doc(user.uid).get();
    final name = (doc.data()?['name'] as String?) ?? '';
    return (name: name, email: user.email ?? '');
  }

  /// Updates the current authenticated user's display name.
  Future<void> updateCurrentUserName(String newName) async {
    final user = firebaseService.auth.currentUser;
    if (user == null) {
      throw StateError('Pengguna belum login.');
    }
    await firebaseService
        .getPublicCollection('users')
        .doc(user.uid)
        .update({'name': newName.trim()});
  }

  /// Loads all Puskesmas documents for admin target management.
  Future<List<PuskesmasModel>> fetchAllPuskesmas() async {
    final snapshot =
        await firebaseService.getPublicCollection('puskesmas').get();
    return snapshot.docs
        .map((doc) => PuskesmasModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Persists Puskesmas screening targets atomically via a Firestore WriteBatch.
  Future<void> savePuskesmasTargets(Map<String, int> targetsById) async {
    if (targetsById.isEmpty) return;
    final batch = firebaseService.firestore.batch();
    final collection = firebaseService.getPublicCollection('puskesmas');

    targetsById.forEach((id, value) {
      batch.set(
        collection.doc(id),
        {
          'screening_target': value,
          'screeningTarget': value,
        },
        SetOptions(merge: true),
      );
    });

    await batch.commit();
  }

  /// Loads all Desa documents for admin target management.
  Future<List<DesaModel>> fetchAllDesa() async {
    final snapshot = await firebaseService.getPublicCollection('desa').get();
    return snapshot.docs
        .map((doc) => DesaModel.fromJson({'id': doc.id, ...doc.data()}))
        .toList();
  }

  /// Persists Desa screening targets atomically via a Firestore WriteBatch.
  Future<void> saveDesaTargets(Map<String, int> targetsById) async {
    if (targetsById.isEmpty) return;
    final batch = firebaseService.firestore.batch();
    final collection = firebaseService.getPublicCollection('desa');

    targetsById.forEach((id, value) {
      batch.set(
        collection.doc(id),
        {'screening_target': value},
        SetOptions(merge: true),
      );
    });

    await batch.commit();
  }

  /// Adds a basic TB education section (`paragraph` or `list`).
  Future<void> addBasicTbInfo({
    required String title,
    required String contentType,
    required String rawContent,
    String? imageUrl,
  }) async {
    final trimmed = rawContent.trim();
    final dynamic content = contentType == 'list'
        ? trimmed.split('\n').where((e) => e.trim().isNotEmpty).toList()
        : trimmed;

    await firebaseService.getPublicCollection('tb_info').add({
      'category': 'basic',
      'title': title.trim(),
      'content': content,
      'type': contentType,
      'imageUrl': imageUrl?.trim() ?? '',
    });
  }

  /// Adds a FAQ item to TB education.
  Future<void> addFaqTbInfo({
    required String question,
    required String answer,
  }) async {
    await firebaseService.getPublicCollection('tb_info').add({
      'category': 'faq',
      'title': question.trim(),
      'content': answer.trim(),
      'type': 'paragraph',
    });
  }
}
