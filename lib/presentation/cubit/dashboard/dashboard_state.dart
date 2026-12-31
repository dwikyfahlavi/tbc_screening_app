import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show DateTimeRange;
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';

/// Quick status filter options for dashboard screening views.
enum ScreeningStatusFilter {
  all,
  suspected,
  safe,
  contactWithSymptoms,
  contactWithoutSymptoms,
}

/// Sortable columns supported by the dashboard data table.
enum ScreeningSortColumn {
  name,
  screeningDate,
  desa,
  status,
}

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardSuccess extends DashboardState {
  final List<ScreeningModel> screeningData;
  final DesaModel? desaInfo;
  final PuskesmasModel? puskesmasInfo;
  final List<DesaModel>? listDesaInfo;
  final List<PuskesmasModel>? listPuskesmas;
  final UserModel? user;

  // Filter & sort state
  final String? selectedPuskesmas;
  final String? selectedDesa;
  final List<DesaModel>? filteredDesaList;
  final List<ScreeningModel>? filteredScreeningData;
  final String searchQuery;
  final ScreeningStatusFilter statusFilter;
  final DateTimeRange? dateRange;
  final ScreeningSortColumn sortColumn;
  final bool sortAscending;

  const DashboardSuccess(
    this.screeningData,
    this.desaInfo,
    this.user, [
    this.puskesmasInfo,
    this.listDesaInfo,
    this.listPuskesmas,
    this.selectedPuskesmas,
    this.selectedDesa,
    this.filteredDesaList,
    this.filteredScreeningData,
    this.searchQuery = '',
    this.statusFilter = ScreeningStatusFilter.all,
    this.dateRange,
    this.sortColumn = ScreeningSortColumn.screeningDate,
    this.sortAscending = false,
  ]);

  DashboardSuccess copyWith({
    List<ScreeningModel>? screeningData,
    DesaModel? desaInfo,
    PuskesmasModel? puskesmasInfo,
    List<DesaModel>? listDesaInfo,
    List<PuskesmasModel>? listPuskesmas,
    UserModel? user,
    String? selectedPuskesmas,
    String? selectedDesa,
    List<DesaModel>? filteredDesaList,
    List<ScreeningModel>? filteredScreeningData,
    String? searchQuery,
    ScreeningStatusFilter? statusFilter,
    DateTimeRange? dateRange,
    ScreeningSortColumn? sortColumn,
    bool? sortAscending,
    bool clearPuskesmas = false,
    bool clearDesa = false,
    bool clearDateRange = false,
  }) {
    return DashboardSuccess(
      screeningData ?? this.screeningData,
      desaInfo ?? this.desaInfo,
      user ?? this.user,
      puskesmasInfo ?? this.puskesmasInfo,
      listDesaInfo ?? this.listDesaInfo,
      listPuskesmas ?? this.listPuskesmas,
      clearPuskesmas ? null : (selectedPuskesmas ?? this.selectedPuskesmas),
      clearDesa ? null : (selectedDesa ?? this.selectedDesa),
      filteredDesaList ?? this.filteredDesaList,
      filteredScreeningData ?? this.filteredScreeningData,
      searchQuery ?? this.searchQuery,
      statusFilter ?? this.statusFilter,
      clearDateRange ? null : (dateRange ?? this.dateRange),
      sortColumn ?? this.sortColumn,
      sortAscending ?? this.sortAscending,
    );
  }

  /// Returns the active screenings list (filtered/sorted or all).
  List<ScreeningModel> get activeScreenings =>
      filteredScreeningData ?? screeningData;

  /// Returns true when any filter criterion is currently active.
  bool get hasActiveFilters =>
      (selectedPuskesmas != null && selectedPuskesmas!.isNotEmpty) ||
      (selectedDesa != null && selectedDesa!.isNotEmpty) ||
      searchQuery.trim().isNotEmpty ||
      statusFilter != ScreeningStatusFilter.all ||
      dateRange != null;

  @override
  List<Object?> get props => [
        screeningData,
        desaInfo,
        puskesmasInfo,
        listDesaInfo,
        listPuskesmas,
        user,
        selectedPuskesmas,
        selectedDesa,
        filteredDesaList,
        filteredScreeningData,
        searchQuery,
        statusFilter,
        dateRange,
        sortColumn,
        sortAscending,
      ];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
