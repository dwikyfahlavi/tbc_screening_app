import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tbc_screening_app/data/datasources/firebase_service.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_state.dart';

class MockFirebaseService extends Mock implements FirebaseService {}

ScreeningModel _makeScreening({
  required String id,
  required String name,
  required String nik,
  required String desa,
  required String puskesmas,
  required DateTime screeningDate,
  String examinerName = 'Dr. Budi',
  bool suspectedTBC = false,
  bool contactHistoryTBC = false,
  bool cough = false,
}) {
  return ScreeningModel(
    id: id,
    name: name,
    nik: nik,
    address: 'Jl. Merdeka',
    occupation: 'Guru',
    dateOfBirth: DateTime(1990, 5, 1),
    gender: 'male',
    phoneNumber: '08123456789',
    email: 'test@example.com',
    temperature: 36.5,
    bloodPressure: '120/80',
    weight: 60,
    height: 170,
    bmi: 20.76,
    bmiCategoryMale: 'Normal',
    bmiCategoryFemale: 'Normal',
    contactHistoryTBC: contactHistoryTBC,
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
    cough: cough,
    weightLoss: false,
    unexplainedFever: false,
    bodyWeakness: false,
    nightSweats: false,
    shortnessOfBreath: false,
    swollenLymphNodes: false,
    suspectedTBC: suspectedTBC,
    screeningDate: screeningDate,
    examinerId: 'ex-1',
    examinerName: examinerName,
    examinerEmail: 'budi@example.com',
    desa: desa,
    puskesmas: puskesmas,
    status: suspectedTBC ? 'Tersangka TBC' : 'Bukan TBC',
  );
}

void main() {
  late MockFirebaseService mockFirebaseService;

  final s1 = _makeScreening(
    id: '1',
    name: 'Andi',
    nik: '3201000000000001',
    desa: 'Desa A',
    puskesmas: 'PKM 1',
    screeningDate: DateTime(2026, 1, 10),
    suspectedTBC: true,
    contactHistoryTBC: true,
    cough: true,
  );
  final s2 = _makeScreening(
    id: '2',
    name: 'Siti',
    nik: '3201000000000002',
    desa: 'Desa B',
    puskesmas: 'PKM 1',
    screeningDate: DateTime(2026, 2, 15),
    suspectedTBC: false,
    contactHistoryTBC: true,
    cough: false,
  );
  final s3 = _makeScreening(
    id: '3',
    name: 'Rudi',
    nik: '3201000000000003',
    desa: 'Desa C',
    puskesmas: 'PKM 2',
    screeningDate: DateTime(2026, 3, 20),
    examinerName: 'Perawat Nia',
    suspectedTBC: false,
  );

  final allScreenings = [s1, s2, s3];
  final adminUser = UserModel(
    name: 'Admin',
    email: 'admin@example.com',
    alamat: 'Desa A',
    role: 'admin',
  );
  final desaList = [
    DesaModel(
        id: 'd1', name: 'Desa A', puskesmas: 'PKM 1', screeningTarget: 10),
    DesaModel(
        id: 'd2', name: 'Desa B', puskesmas: 'PKM 1', screeningTarget: 20),
    DesaModel(
        id: 'd3', name: 'Desa C', puskesmas: 'PKM 2', screeningTarget: 15),
  ];
  final pkmList = [
    PuskesmasModel(id: 'p1', name: 'PKM 1', screeningTarget: 30),
    PuskesmasModel(id: 'p2', name: 'PKM 2', screeningTarget: 15),
  ];

  DashboardSuccess buildSeededState() => DashboardSuccess(
        allScreenings,
        null,
        adminUser,
        null,
        desaList,
        pkmList,
      );

  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    mockFirebaseService = MockFirebaseService();
  });

  group('DashboardCubit', () {
    test('getScreeningStatusCounts aggregates suspected and contact buckets',
        () {
      // Arrange
      final cubit = DashboardCubit(firebaseService: mockFirebaseService);

      // Act
      final counts = cubit.getScreeningStatusCounts(allScreenings);

      // Assert
      expect(counts['Suspected TBC'], 1);
      expect(counts['Not Suspected TBC'], 2);
      expect(counts['Contact With Symptoms'], 1);
      expect(counts['Contact Without Symptoms'], 1);
    });

    blocTest<DashboardCubit, DashboardState>(
      'searchScreenings filters by name, NIK, or examiner',
      build: () => DashboardCubit(firebaseService: mockFirebaseService),
      seed: buildSeededState,
      act: (cubit) => cubit.searchScreenings('nia'),
      verify: (cubit) {
        final state = cubit.state as DashboardSuccess;
        expect(state.activeScreenings, [s3]);
        expect(state.hasActiveFilters, isTrue);
      },
    );

    blocTest<DashboardCubit, DashboardState>(
      'filterByPuskesmas and filterByDesa cascade cleanly',
      build: () => DashboardCubit(firebaseService: mockFirebaseService),
      seed: buildSeededState,
      act: (cubit) {
        cubit.filterByPuskesmas('PKM 1');
        cubit.filterByDesa('Desa B');
      },
      verify: (cubit) {
        final state = cubit.state as DashboardSuccess;
        expect(state.selectedPuskesmas, 'PKM 1');
        expect(state.selectedDesa, 'Desa B');
        expect(state.filteredDesaList?.length, 2);
        expect(state.activeScreenings, [s2]);
      },
    );

    blocTest<DashboardCubit, DashboardState>(
      'filterByStatus filters suspected and contactWithoutSymptoms',
      build: () => DashboardCubit(firebaseService: mockFirebaseService),
      seed: buildSeededState,
      act: (cubit) =>
          cubit.filterByStatus(ScreeningStatusFilter.contactWithoutSymptoms),
      verify: (cubit) {
        final state = cubit.state as DashboardSuccess;
        expect(state.activeScreenings, [s2]);
      },
    );

    blocTest<DashboardCubit, DashboardState>(
      'filterByDateRange includes boundary days inclusively',
      build: () => DashboardCubit(firebaseService: mockFirebaseService),
      seed: buildSeededState,
      act: (cubit) => cubit.filterByDateRange(
        DateTimeRange(
          start: DateTime(2026, 2, 1),
          end: DateTime(2026, 2, 28),
        ),
      ),
      verify: (cubit) {
        final state = cubit.state as DashboardSuccess;
        expect(state.activeScreenings, [s2]);
      },
    );

    blocTest<DashboardCubit, DashboardState>(
      'sortScreenings orders ascending by name',
      build: () => DashboardCubit(firebaseService: mockFirebaseService),
      seed: buildSeededState,
      act: (cubit) => cubit.sortScreenings(ScreeningSortColumn.name, true),
      verify: (cubit) {
        final state = cubit.state as DashboardSuccess;
        expect(
          state.activeScreenings.map((s) => s.name).toList(),
          ['Andi', 'Rudi', 'Siti'],
        );
      },
    );

    blocTest<DashboardCubit, DashboardState>(
      'resetFilters clears all active criteria',
      build: () => DashboardCubit(firebaseService: mockFirebaseService),
      seed: buildSeededState,
      act: (cubit) {
        cubit.filterByPuskesmas('PKM 1');
        cubit.searchScreenings('Andi');
        cubit.filterByStatus(ScreeningStatusFilter.suspected);
        cubit.resetFilters();
      },
      verify: (cubit) {
        final state = cubit.state as DashboardSuccess;
        expect(state.hasActiveFilters, isFalse);
        expect(state.activeScreenings.length, 3);
      },
    );

    test('getRegionSummaries aggregates Puskesmas and Desa counts & targets',
        () {
      // Arrange
      final cubit = DashboardCubit(firebaseService: mockFirebaseService);
      final seeded = buildSeededState();

      // Act
      final puskRows = cubit.getRegionSummaries(seeded, byDesa: false);
      final desaRows = cubit.getRegionSummaries(seeded, byDesa: true);

      // Assert
      expect(puskRows.length, 2);
      final pkm1 = puskRows.firstWhere((r) => r.name == 'PKM 1');
      expect(pkm1.totalScreened, 2);
      expect(pkm1.target, 30);
      expect(pkm1.suspectedCount, 1);
      expect(pkm1.contactWithSymptomsCount, 1);

      expect(desaRows.length, 3);
      final desaA = desaRows.firstWhere((r) => r.name == 'Desa A');
      expect(desaA.parentName, 'PKM 1');
      expect(desaA.attainmentPercent, closeTo(10.0, 0.01));
    });

    test('getScreeningTrend aggregates monthly and weekly buckets', () {
      // Arrange
      final cubit = DashboardCubit(firebaseService: mockFirebaseService);

      // Act
      final monthly = cubit.getScreeningTrend(allScreenings, weekly: false);
      final weekly = cubit.getScreeningTrend(allScreenings, weekly: true);
      final empty = cubit.getScreeningTrend(const [], weekly: false);

      // Assert
      expect(empty, isEmpty);
      expect(monthly.length, 3);
      expect(monthly.first.totalCount, 1);
      expect(monthly.first.suspectedCount, 1);
      expect(weekly.length, 3);
    });
  });
}
