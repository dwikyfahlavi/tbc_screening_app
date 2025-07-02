import 'package:equatable/equatable.dart';
import 'package:tbc_screening_app/data/models/desa_model.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:tbc_screening_app/data/models/user_model.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardSuccess extends DashboardState {
  final List<ScreeningModel> screeningData;
  final DesaModel? desaInfo;
  final List<DesaModel>? listDesaInfo;
  final UserModel? user;
  const DashboardSuccess(this.screeningData, this.desaInfo, this.user,
      [this.listDesaInfo]);
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);

  @override
  List<Object> get props => [message];
}
