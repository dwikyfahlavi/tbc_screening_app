import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tbc_screening_app/data/datasources/firebase_service.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/data/models/region_summary_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/models/screening_trend_point.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';
import 'package:tbc_screening_app/presentation/cubit/dashboard/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final FirebaseService firebaseService;

  DashboardCubit({FirebaseService? firebaseService})
      : firebaseService = firebaseService ??
            FirebaseService(
              firestore: FirebaseFirestore.instance,
              auth: FirebaseAuth.instance,
            ),
        super(DashboardInitial());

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
    screeningData.sort((a, b) => b.screeningDate.compareTo(a.screeningDate));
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

  /// Composes all active filters (Puskesmas, Desa, status, date range, search)
  /// and applies the current sort configuration in one deterministic pass.
  List<ScreeningModel> _applyFilters({
    required List<ScreeningModel> source,
    String? selectedPuskesmas,
    String? selectedDesa,
    required ScreeningStatusFilter statusFilter,
    DateTimeRange? dateRange,
    required String searchQuery,
    required ScreeningSortColumn sortColumn,
    required bool sortAscending,
  }) {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    final DateTime? rangeStart = dateRange == null
        ? null
        : DateTime(dateRange.start.year, dateRange.start.month,
            dateRange.start.day, 0, 0, 0);
    final DateTime? rangeEnd = dateRange == null
        ? null
        : DateTime(dateRange.end.year, dateRange.end.month, dateRange.end.day,
            23, 59, 59, 999);

    final filtered = source.where((s) {
      if (selectedPuskesmas != null &&
          selectedPuskesmas.isNotEmpty &&
          s.puskesmas != selectedPuskesmas) {
        return false;
      }
      if (selectedDesa != null &&
          selectedDesa.isNotEmpty &&
          s.desa != selectedDesa) {
        return false;
      }

      switch (statusFilter) {
        case ScreeningStatusFilter.all:
          break;
        case ScreeningStatusFilter.suspected:
          if (!s.suspectedTBC) return false;
          break;
        case ScreeningStatusFilter.safe:
          if (s.suspectedTBC) return false;
          break;
        case ScreeningStatusFilter.contactWithSymptoms:
          if (!(_hasContact(s) && _hasSymptoms(s))) return false;
          break;
        case ScreeningStatusFilter.contactWithoutSymptoms:
          if (!(_hasContact(s) && !_hasSymptoms(s))) return false;
          break;
      }

      if (rangeStart != null && s.screeningDate.isBefore(rangeStart)) {
        return false;
      }
      if (rangeEnd != null && s.screeningDate.isAfter(rangeEnd)) {
        return false;
      }

      if (normalizedQuery.isNotEmpty) {
        final matches = s.name.toLowerCase().contains(normalizedQuery) ||
            s.nik.toLowerCase().contains(normalizedQuery) ||
            s.examinerName.toLowerCase().contains(normalizedQuery) ||
            s.desa.toLowerCase().contains(normalizedQuery) ||
            (s.puskesmas ?? '').toLowerCase().contains(normalizedQuery);
        if (!matches) return false;
      }

      return true;
    }).toList();

    filtered.sort((a, b) {
      int cmp;
      switch (sortColumn) {
        case ScreeningSortColumn.name:
          cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
          break;
        case ScreeningSortColumn.screeningDate:
          cmp = a.screeningDate.compareTo(b.screeningDate);
          break;
        case ScreeningSortColumn.desa:
          cmp = a.desa.toLowerCase().compareTo(b.desa.toLowerCase());
          break;
        case ScreeningSortColumn.status:
          cmp = a.status.toLowerCase().compareTo(b.status.toLowerCase());
          break;
      }
      return sortAscending ? cmp : -cmp;
    });

    return filtered;
  }

  void _emitFiltered(
    DashboardSuccess currentState, {
    String? selectedPuskesmas,
    bool clearPuskesmas = false,
    String? selectedDesa,
    bool clearDesa = false,
    List<DesaModel>? filteredDesaList,
    String? searchQuery,
    ScreeningStatusFilter? statusFilter,
    DateTimeRange? dateRange,
    bool clearDateRange = false,
    ScreeningSortColumn? sortColumn,
    bool? sortAscending,
  }) {
    final nextPuskesmas = clearPuskesmas
        ? null
        : (selectedPuskesmas ?? currentState.selectedPuskesmas);
    final nextDesa =
        clearDesa ? null : (selectedDesa ?? currentState.selectedDesa);
    final nextQuery = searchQuery ?? currentState.searchQuery;
    final nextStatus = statusFilter ?? currentState.statusFilter;
    final nextRange =
        clearDateRange ? null : (dateRange ?? currentState.dateRange);
    final nextSortColumn = sortColumn ?? currentState.sortColumn;
    final nextSortAscending = sortAscending ?? currentState.sortAscending;

    final filteredScreenings = _applyFilters(
      source: currentState.screeningData,
      selectedPuskesmas: nextPuskesmas,
      selectedDesa: nextDesa,
      statusFilter: nextStatus,
      dateRange: nextRange,
      searchQuery: nextQuery,
      sortColumn: nextSortColumn,
      sortAscending: nextSortAscending,
    );

    emit(currentState.copyWith(
      selectedPuskesmas: selectedPuskesmas,
      clearPuskesmas: clearPuskesmas,
      selectedDesa: selectedDesa,
      clearDesa: clearDesa,
      filteredDesaList: filteredDesaList,
      filteredScreeningData: filteredScreenings,
      searchQuery: nextQuery,
      statusFilter: nextStatus,
      dateRange: dateRange,
      clearDateRange: clearDateRange,
      sortColumn: nextSortColumn,
      sortAscending: nextSortAscending,
    ));
  }

  /// Called when the admin selects a Puskesmas filter.
  /// Filters the screening data and updates the desa dropdown.
  void filterByPuskesmas(String? puskesmasName) {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;

    if (puskesmasName == null || puskesmasName.isEmpty) {
      _emitFiltered(
        currentState,
        clearPuskesmas: true,
        clearDesa: true,
        filteredDesaList: currentState.listDesaInfo ?? [],
      );
      return;
    }

    final filteredDesa = (currentState.listDesaInfo ?? [])
        .where((d) => d.puskesmas == puskesmasName)
        .toList();

    _emitFiltered(
      currentState,
      selectedPuskesmas: puskesmasName,
      clearDesa: true,
      filteredDesaList: filteredDesa,
    );
  }

  /// Called when the admin selects a Desa filter (after Puskesmas is selected).
  void filterByDesa(String? desaName) {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;

    if (desaName == null || desaName.isEmpty) {
      _emitFiltered(currentState, clearDesa: true);
      return;
    }

    _emitFiltered(currentState, selectedDesa: desaName);
  }

  /// Updates the free-text search query (matches name, NIK, examiner, desa, PKM).
  void searchScreenings(String query) {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;
    _emitFiltered(currentState, searchQuery: query);
  }

  /// Updates the quick status chip filter.
  void filterByStatus(ScreeningStatusFilter filter) {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;
    _emitFiltered(currentState, statusFilter: filter);
  }

  /// Updates or clears the inclusive screening date range filter.
  void filterByDateRange(DateTimeRange? range) {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;
    if (range == null) {
      _emitFiltered(currentState, clearDateRange: true);
    } else {
      _emitFiltered(currentState, dateRange: range);
    }
  }

  /// Updates sorting for the desktop data table and list.
  void sortScreenings(ScreeningSortColumn column, bool ascending) {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;
    _emitFiltered(
      currentState,
      sortColumn: column,
      sortAscending: ascending,
    );
  }

  /// Resets all filters while keeping current sort order.
  void resetFilters() {
    final currentState = state;
    if (currentState is! DashboardSuccess) return;

    _emitFiltered(
      currentState,
      clearPuskesmas: true,
      clearDesa: true,
      filteredDesaList: currentState.listDesaInfo ?? [],
      searchQuery: '',
      statusFilter: ScreeningStatusFilter.all,
      clearDateRange: true,
    );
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

  /// Aggregates screening counts & targets per Puskesmas or per Desa for Admin comparison.
  List<RegionSummaryRow> getRegionSummaries(
    DashboardSuccess currentState, {
    required bool byDesa,
  }) {
    final source = currentState.screeningData;
    if (!byDesa) {
      final puskList = currentState.listPuskesmas ?? [];
      final Map<String, int> targets = {
        for (final p in puskList)
          if (p.name != null && p.name!.isNotEmpty)
            p.name!: p.screeningTarget ?? 0,
      };
      final Map<String, List<ScreeningModel>> grouped = {
        for (final name in targets.keys) name: <ScreeningModel>[],
      };
      for (final s in source) {
        final key = (s.puskesmas == null || s.puskesmas!.isEmpty)
            ? 'Tanpa Puskesmas'
            : s.puskesmas!;
        grouped.putIfAbsent(key, () => <ScreeningModel>[]).add(s);
      }

      return grouped.entries.map((entry) {
        final items = entry.value;
        return RegionSummaryRow(
          name: entry.key,
          totalScreened: items.length,
          target: targets[entry.key] ?? 0,
          suspectedCount: items.where((s) => s.suspectedTBC).length,
          contactWithSymptomsCount:
              items.where((s) => _hasContact(s) && _hasSymptoms(s)).length,
        );
      }).toList()
        ..sort((a, b) => b.attainmentPercent.compareTo(a.attainmentPercent));
    }

    final desaList = currentState.listDesaInfo ?? [];
    final Map<String, DesaModel> desaByName = {
      for (final d in desaList)
        if (d.name != null && d.name!.isNotEmpty) d.name!: d,
    };
    final Map<String, List<ScreeningModel>> grouped = {
      for (final name in desaByName.keys) name: <ScreeningModel>[],
    };
    for (final s in source) {
      final key = s.desa.isEmpty ? 'Tanpa Desa' : s.desa;
      grouped.putIfAbsent(key, () => <ScreeningModel>[]).add(s);
    }

    return grouped.entries
        .where((entry) {
          if (currentState.selectedPuskesmas == null ||
              currentState.selectedPuskesmas!.isEmpty) {
            return true;
          }
          final meta = desaByName[entry.key];
          if (meta != null) {
            return meta.puskesmas == currentState.selectedPuskesmas;
          }
          return entry.value
              .any((s) => s.puskesmas == currentState.selectedPuskesmas);
        })
        .map((entry) {
          final items = entry.value;
          final meta = desaByName[entry.key];
          return RegionSummaryRow(
            name: entry.key,
            parentName: meta?.puskesmas ??
                (items.isNotEmpty ? items.first.puskesmas : null),
            totalScreened: items.length,
            target: meta?.screeningTarget ?? 0,
            suspectedCount: items.where((s) => s.suspectedTBC).length,
            contactWithSymptomsCount:
                items.where((s) => _hasContact(s) && _hasSymptoms(s)).length,
          );
        })
        .toList()
      ..sort((a, b) => b.attainmentPercent.compareTo(a.attainmentPercent));
  }

  /// Groups [screenings] into chronological weekly or monthly time buckets.
  List<ScreeningTrendPoint> getScreeningTrend(
    List<ScreeningModel> screenings, {
    required bool weekly,
  }) {
    if (screenings.isEmpty) return [];

    final Map<DateTime, ({int total, int suspected})> buckets = {};
    for (final s in screenings) {
      final d = s.screeningDate;
      final DateTime bucketStart;
      if (weekly) {
        // Normalize to Monday of the screening's ISO week.
        final normalizedDay = DateTime(d.year, d.month, d.day);
        bucketStart =
            normalizedDay.subtract(Duration(days: normalizedDay.weekday - 1));
      } else {
        bucketStart = DateTime(d.year, d.month, 1);
      }

      final current = buckets[bucketStart] ?? (total: 0, suspected: 0);
      buckets[bucketStart] = (
        total: current.total + 1,
        suspected: current.suspected + (s.suspectedTBC ? 1 : 0),
      );
    }

    final sortedKeys = buckets.keys.toList()..sort();
    final labelFmt =
        weekly ? DateFormat('dd MMM', 'id_ID') : DateFormat('MMM yy', 'id_ID');

    return sortedKeys.map((start) {
      final counts = buckets[start]!;
      return ScreeningTrendPoint(
        label: labelFmt.format(start),
        periodStart: start,
        totalCount: counts.total,
        suspectedCount: counts.suspected,
      );
    }).toList();
  }
}
