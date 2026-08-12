// lib/presentation/cubit/login/login_cubit.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'login_state.dart';

// Cubit responsible for handling login and registration logic.
class LoginCubit extends Cubit<LoginState> {
  // FirebaseAuth instance for interacting with Firebase Authentication.
  final FirebaseAuth _auth;

  // Constructor initializes the Cubit with an initial state and FirebaseAuth instance.
  LoginCubit(this._auth) : super(LoginInitial());

  // Method to handle user sign-in with email and password.
  Future<void> signIn(String email, String password) async {
    // Emit loading state to indicate an operation is in progress.
    emit(LoginLoading());
    try {
      // Attempt to sign in with Firebase.
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // Emit success state if sign-in is successful.
      emit(const LoginSuccess(message: 'Login successful!'));
    } on FirebaseAuthException catch (e) {
      // Catch specific Firebase authentication exceptions.
      String errorMessage;
      if (e.code == 'user-not-found') {
        errorMessage = 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Wrong password provided for that user.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'The email address is not valid.';
      } else if (e.code == 'user-disabled') {
        errorMessage = 'This user account has been disabled.';
      } else if (e.code == 'too-many-requests') {
        errorMessage = 'Too many requests. Please try again later.';
      } else {
        errorMessage =
            'Login failed: ${e.message ?? "An unknown error occurred."}';
      }
      // Emit error state with a specific message.
      emit(LoginError(errorMessage));
    } catch (e) {
      // Catch any other unexpected errors.
      emit(LoginError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  // Method to handle new user registration with email and password.
  Future<void> register(String email, String password) async {
    // Emit loading state.
    emit(LoginLoading());
    try {
      // Attempt to create a new user with Firebase.
      await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      // Emit success state if registration is successful.
      emit(const LoginSuccess(
          message: 'Registration successful! Please log in.'));
    } on FirebaseAuthException catch (e) {
      // Catch specific Firebase authentication exceptions for registration.
      String errorMessage;
      if (e.code == 'weak-password') {
        errorMessage = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'The account already exists for that email.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'The email address is not valid.';
      } else {
        errorMessage =
            'Registration failed: ${e.message ?? "An unknown error occurred."}';
      }
      // Emit error state.
      emit(LoginError(errorMessage));
    } catch (e) {
      // Catch any other unexpected errors.
      emit(LoginError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  // Method to handle user logout.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      emit(const LoginSuccess(
          message:
              'Logged out successfully.')); // Optionally emit a success state
      // You might want to transition to LoginInitial or handle navigation externally after logout.
    } catch (e) {
      emit(LoginError('Failed to logout: ${e.toString()}'));
    }
  }
}
