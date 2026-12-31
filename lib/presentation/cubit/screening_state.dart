import 'package:equatable/equatable.dart';

abstract class ScreeningState extends Equatable {
  const ScreeningState();

  @override
  List<Object> get props => [];
}

class ScreeningInitial extends ScreeningState {}

class ScreeningLoading extends ScreeningState {}

class ScreeningSuccess extends ScreeningState {}

class ScreeningQueuedOffline extends ScreeningState {
  final int pendingCount;
  const ScreeningQueuedOffline(this.pendingCount);

  @override
  List<Object> get props => [pendingCount];
}

class ScreeningSyncComplete extends ScreeningState {
  final int syncedCount;
  final int remainingCount;
  const ScreeningSyncComplete({
    required this.syncedCount,
    required this.remainingCount,
  });

  @override
  List<Object> get props => [syncedCount, remainingCount];
}

class ScreeningError extends ScreeningState {
  final String message;
  const ScreeningError(this.message);

  @override
  List<Object> get props => [message];
}
