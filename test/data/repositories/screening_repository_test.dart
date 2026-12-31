import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tbc_screening_app/core/error/failures.dart';
import 'package:tbc_screening_app/data/datasources/screening_remote_datasource.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/repositories/screening_repository.dart';

class MockScreeningRemoteDataSource extends Mock
    implements ScreeningRemoteDataSource {}

void main() {
  late MockScreeningRemoteDataSource mockRemoteDataSource;
  late ScreeningRepository repository;

  final sampleScreening = ScreeningModel(
    name: 'Andi',
    nik: '3201000000000001',
    address: 'Jl. Merdeka',
    occupation: 'Guru',
    dateOfBirth: DateTime(1990, 1, 1),
    gender: 'male',
    phoneNumber: '08123456789',
    email: 'andi@example.com',
    temperature: 36.5,
    bloodPressure: '120/80',
    weight: 60,
    height: 170,
    bmi: 20.76,
    bmiCategoryMale: 'Normal',
    bmiCategoryFemale: 'Normal',
    contactHistoryTBC: false,
    contactHistoryTBCRO: false,
    diagnosedBeforeTBC: false,
    diagnosedBeforeTBCRO: false,
    everTreatedTBC: false,
    incompleteTBCtreatment: false,
    malnutrition: false,
    smokerPassiveSmoker: false,
    diabetesHistory: false,
    elderly: false,
    pregnantWoman: false,
    cough: false,
    weightLoss: false,
    unexplainedFever: false,
    bodyWeakness: false,
    nightSweats: false,
    shortnessOfBreath: false,
    swollenLymphNodes: false,
    suspectedTBC: false,
    screeningDate: DateTime(2026, 1, 10),
    examinerId: 'ex-1',
    examinerName: 'Dr. Budi',
    examinerEmail: 'budi@example.com',
    desa: 'Desa A',
    status: 'Bukan TBC',
  );

  setUp(() {
    mockRemoteDataSource = MockScreeningRemoteDataSource();
    repository = ScreeningRepository(mockRemoteDataSource);
  });

  group('ScreeningRepository.saveScreeningData', () {
    test('returns Right(unit) when datasource succeeds', () async {
      // Arrange
      when(() => mockRemoteDataSource.saveScreeningData(sampleScreening))
          .thenAnswer((_) async => unit);

      // Act
      final result = await repository.saveScreeningData(sampleScreening);

      // Assert
      expect(result, const Right<Failure, Unit>(unit));
      verify(() => mockRemoteDataSource.saveScreeningData(sampleScreening))
          .called(1);
    });

    test('maps ServerFailure to Left(ServerFailure)', () async {
      // Arrange
      when(() => mockRemoteDataSource.saveScreeningData(sampleScreening))
          .thenThrow(ServerFailure(message: 'Permission denied'));

      // Act
      final result = await repository.saveScreeningData(sampleScreening);

      // Assert
      expect(result, Left<Failure, Unit>(ServerFailure(message: 'Permission denied')));
    });

    test('maps unexpected Exception to Left(ServerFailure)', () async {
      // Arrange
      when(() => mockRemoteDataSource.saveScreeningData(sampleScreening))
          .thenThrow(Exception('Network down'));

      // Act
      final result = await repository.saveScreeningData(sampleScreening);

      // Assert
      expect(result.isLeft(), isTrue);
    });
  });

  group('ScreeningRepository.updateScreeningStatus', () {
    test('returns Right(unit) when update succeeds', () async {
      // Arrange
      when(() => mockRemoteDataSource.updateScreeningStatus('doc-1', 'Dirujuk'))
          .thenAnswer((_) async => unit);

      // Act
      final result = await repository.updateScreeningStatus('doc-1', 'Dirujuk');

      // Assert
      expect(result, const Right<Failure, Unit>(unit));
      verify(() => mockRemoteDataSource.updateScreeningStatus('doc-1', 'Dirujuk'))
          .called(1);
    });

    test('maps ServerFailure to Left(ServerFailure)', () async {
      // Arrange
      when(() => mockRemoteDataSource.updateScreeningStatus('doc-1', 'Dirujuk'))
          .thenThrow(ServerFailure(message: 'Update failed'));

      // Act
      final result = await repository.updateScreeningStatus('doc-1', 'Dirujuk');

      // Assert
      expect(
        result,
        Left<Failure, Unit>(ServerFailure(message: 'Update failed')),
      );
    });
  });

  group('ScreeningRepository.deleteScreening', () {
    test('returns Right(unit) when delete succeeds', () async {
      // Arrange
      when(() => mockRemoteDataSource.deleteScreening('doc-1'))
          .thenAnswer((_) async => unit);

      // Act
      final result = await repository.deleteScreening('doc-1');

      // Assert
      expect(result, const Right<Failure, Unit>(unit));
      verify(() => mockRemoteDataSource.deleteScreening('doc-1')).called(1);
    });

    test('maps unexpected Exception to Left(ServerFailure)', () async {
      // Arrange
      when(() => mockRemoteDataSource.deleteScreening('doc-1'))
          .thenThrow(Exception('Delete failed'));

      // Act
      final result = await repository.deleteScreening('doc-1');

      // Assert
      expect(result.isLeft(), isTrue);
    });
  });
}
