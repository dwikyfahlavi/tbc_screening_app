import 'package:equatable/equatable.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';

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

  // Filter state
  final String? selectedPuskesmas;
  final String? selectedDesa;
  final List<DesaModel>? filteredDesaList;
  final List<ScreeningModel>? filteredScreeningData;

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
    bool clearPuskesmas = false,
    bool clearDesa = false,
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
    );
  }

  /// Returns the active screenings list (filtered or all).
  List<ScreeningModel> get activeScreenings =>
      filteredScreeningData ?? screeningData;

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
      ];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
