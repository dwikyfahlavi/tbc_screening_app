import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tbc_screening_app/data/datasources/firebase_service.dart';
import 'package:tbc_screening_app/data/repositories/admin_repository.dart';

class MockFirebaseService extends Mock implements FirebaseService {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockWriteBatch extends Mock implements WriteBatch {}

// ignore: subtype_of_sealed_class
class MockCollectionReference extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockDocumentReference extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

void main() {
  late MockFirebaseService mockFirebaseService;
  late MockFirebaseFirestore mockFirestore;
  late MockCollectionReference mockCollection;
  late MockDocumentReference mockDocRef;
  late MockWriteBatch mockBatch;
  late AdminRepository repository;

  setUp(() {
    mockFirebaseService = MockFirebaseService();
    mockFirestore = MockFirebaseFirestore();
    mockCollection = MockCollectionReference();
    mockDocRef = MockDocumentReference();
    mockBatch = MockWriteBatch();
    repository = AdminRepository(mockFirebaseService);

    when(() => mockFirebaseService.firestore).thenReturn(mockFirestore);
  });

  group('AdminRepository', () {
    test('batchUpdateScreeningStatus updates all valid IDs via WriteBatch',
        () async {
      // Arrange
      when(() => mockFirebaseService.getPublicCollection('screenings'))
          .thenReturn(mockCollection);
      when(() => mockCollection.doc(any())).thenReturn(mockDocRef);
      when(() => mockFirestore.batch()).thenReturn(mockBatch);
      when(() => mockBatch.update(mockDocRef, {'status': 'Dirujuk'}))
          .thenReturn(null);
      when(() => mockBatch.commit()).thenAnswer((_) async {});

      // Act
      await repository.batchUpdateScreeningStatus(
        screeningIds: ['s1', 's2', '  '],
        status: ' Dirujuk ',
      );

      // Assert
      verify(() => mockCollection.doc('s1')).called(1);
      verify(() => mockCollection.doc('s2')).called(1);
      verify(() => mockBatch.update(mockDocRef, {'status': 'Dirujuk'}))
          .called(2);
      verify(() => mockBatch.commit()).called(1);
    });

    test('updateTbInfo converts list type into trimmed non-empty lines',
        () async {
      // Arrange
      when(() => mockFirebaseService.getPublicCollection('tb_info'))
          .thenReturn(mockCollection);
      when(() => mockCollection.doc('info-1')).thenReturn(mockDocRef);
      when(() => mockDocRef.update(any())).thenAnswer((_) async {});

      // Act
      await repository.updateTbInfo(
        id: 'info-1',
        title: ' Gejala ',
        category: 'basic',
        type: 'list',
        rawContent: 'Batuk\n\nDemam  ',
        imageUrl: ' https://img.test/a.png ',
      );

      // Assert
      verify(
        () => mockDocRef.update({
          'category': 'basic',
          'title': 'Gejala',
          'content': ['Batuk', 'Demam'],
          'type': 'list',
          'image_url': 'https://img.test/a.png',
          'imageUrl': 'https://img.test/a.png',
        }),
      ).called(1);
    });

    test('deleteTbInfo deletes document by ID', () async {
      // Arrange
      when(() => mockFirebaseService.getPublicCollection('tb_info'))
          .thenReturn(mockCollection);
      when(() => mockCollection.doc('info-1')).thenReturn(mockDocRef);
      when(() => mockDocRef.delete()).thenAnswer((_) async {});

      // Act
      await repository.deleteTbInfo('info-1');

      // Assert
      verify(() => mockDocRef.delete()).called(1);
    });

    test('updateUserAssignment updates role, puskesmas, and alamat', () async {
      // Arrange
      when(() => mockFirebaseService.getPublicCollection('users'))
          .thenReturn(mockCollection);
      when(() => mockCollection.doc('uid-1')).thenReturn(mockDocRef);
      when(() => mockDocRef.update(any())).thenAnswer((_) async {});

      // Act
      await repository.updateUserAssignment(
        uid: 'uid-1',
        role: 'admin',
        puskesmas: 'PKM 1',
        alamat: 'Desa A',
      );

      // Assert
      verify(
        () => mockDocRef.update({
          'role': 'admin',
          'puskesmas': 'PKM 1',
          'alamat': 'Desa A',
        }),
      ).called(1);
    });
  });
}
