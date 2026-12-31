import 'package:equatable/equatable.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/puskesmas_model.dart';

abstract class RegistrationState extends Equatable {
  const RegistrationState();

  @override
  List<Object?> get props => [];
}

class RegistrationInitial extends RegistrationState {}

class RegistrationLoading extends RegistrationState {}

/// State emitted when puskesmas list has been loaded successfully.
class RegistrationPuskesmasLoaded extends RegistrationState {
  final List<PuskesmasModel> puskesmasList;
  final String? selectedPuskesmas;
  final List<DesaModel> desaList;
  final String? selectedDesa;
  final bool isLoadingDesa;
  final bool isSubmitting;
  final String? submitError;
  final bool isRegistered;

  const RegistrationPuskesmasLoaded({
    required this.puskesmasList,
    this.selectedPuskesmas,
    this.desaList = const [],
    this.selectedDesa,
    this.isLoadingDesa = false,
    this.isSubmitting = false,
    this.submitError,
    this.isRegistered = false,
  });

  RegistrationPuskesmasLoaded copyWith({
    List<PuskesmasModel>? puskesmasList,
    String? selectedPuskesmas,
    List<DesaModel>? desaList,
    String? selectedDesa,
    bool? isLoadingDesa,
    bool? isSubmitting,
    String? submitError,
    bool? isRegistered,
    bool clearSelectedDesa = false,
    bool clearSubmitError = false,
  }) {
    return RegistrationPuskesmasLoaded(
      puskesmasList: puskesmasList ?? this.puskesmasList,
      selectedPuskesmas: selectedPuskesmas ?? this.selectedPuskesmas,
      desaList: desaList ?? this.desaList,
      selectedDesa:
          clearSelectedDesa ? null : (selectedDesa ?? this.selectedDesa),
      isLoadingDesa: isLoadingDesa ?? this.isLoadingDesa,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
      isRegistered: isRegistered ?? this.isRegistered,
    );
  }

  @override
  List<Object?> get props => [
        puskesmasList,
        selectedPuskesmas,
        desaList,
        selectedDesa,
        isLoadingDesa,
        isSubmitting,
        submitError,
        isRegistered,
      ];
}

class RegistrationError extends RegistrationState {
  final String message;
  const RegistrationError(this.message);

  @override
  List<Object?> get props => [message];
}
