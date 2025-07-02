import 'package:equatable/equatable.dart';

abstract class ScreeningState extends Equatable {
  const ScreeningState();

  @override
  List<Object> get props => [];
}

class ScreeningInitial extends ScreeningState {}

class ScreeningLoading extends ScreeningState {}

class ScreeningSuccess extends ScreeningState {}

class ScreeningError extends ScreeningState {
  final String message;
  const ScreeningError(this.message);

  @override
  List<Object> get props => [message];
}
