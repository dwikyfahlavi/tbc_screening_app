import 'package:equatable/equatable.dart';

// Abstract base class for all Login states.
abstract class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object> get props => [];
}

// Initial state before any login/registration attempt.
class LoginInitial extends LoginState {}

// State indicating that a login/registration operation is in progress.
class LoginLoading extends LoginState {}

// State indicating a successful login or registration.
class LoginSuccess extends LoginState {
  final String message; // Optional success message
  const LoginSuccess({this.message = 'Operation successful!'});

  @override
  List<Object> get props => [message];
}

// State indicating a successful user sign-out.
class LoginSignedOut extends LoginState {
  final String message;
  const LoginSignedOut({this.message = 'Logged out successfully.'});

  @override
  List<Object> get props => [message];
}

// State indicating an error during login or registration.
class LoginError extends LoginState {
  final String message; // Error message to display to the user
  const LoginError(this.message);

  @override
  List<Object> get props => [message];
}
