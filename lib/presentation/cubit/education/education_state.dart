import 'package:equatable/equatable.dart';
import 'package:tbc_screening_app/data/models/tb_info_model.dart';

abstract class EducationState extends Equatable {
  const EducationState();

  @override
  List<Object> get props => [];
}

class EducationInitial extends EducationState {}

class EducationLoading extends EducationState {}

class EducationSuccess extends EducationState {
  final List<TbInfo> tbInfo;
  const EducationSuccess(this.tbInfo);
}

class EducationError extends EducationState {
  final String message;
  const EducationError(this.message);

  @override
  List<Object> get props => [message];
}
